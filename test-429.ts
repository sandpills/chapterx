#!/usr/bin/env npx ts-node

import { Client, GatewayIntentBits, TextChannel } from 'discord.js'
import * as fs from 'fs'

// Test script to verify 429 rate limiting on fetchPinned

async function testWithCurl(token: string, channelId: string) {
  console.log('\n=== Testing with curl ===')
  const { execSync } = await import('child_process')

  try {
    const result = execSync(
      `curl -s -w "\\n%{http_code}" -H "Authorization: Bot ${token}" https://discord.com/api/v10/channels/${channelId}/pins`,
      { encoding: 'utf8', timeout: 10000 }
    )
    const lines = result.trim().split('\n')
    const statusCode = lines.pop()
    const body = lines.join('\n')

    console.log(`Status code: ${statusCode}`)
    if (statusCode === '429') {
      console.log('🚨 RATE LIMITED! Body:', body)
      const parsed = JSON.parse(body)
      console.log(`Retry after: ${parsed.retry_after}s`)
    } else if (statusCode === '200') {
      console.log('✅ Success - no rate limit')
      const parsed = JSON.parse(body)
      console.log(`Found ${parsed.length} pinned messages`)
    } else {
      console.log('Response:', body.substring(0, 200))
    }
  } catch (e: any) {
    console.log('Curl error:', e.message)
  }
}

async function testWithDiscordJS(token: string, channelId: string) {
  console.log('\n=== Testing with Discord.js ===')

  const client = new Client({
    intents: [GatewayIntentBits.Guilds, GatewayIntentBits.GuildMessages]
  })

  return new Promise<void>((resolve) => {
    const timeout = setTimeout(() => {
      console.log('🚨 TIMEOUT - Discord.js hung for 10 seconds')
      client.destroy()
      resolve()
    }, 10000)

    client.once('ready', async () => {
      console.log(`Logged in as ${client.user?.tag}`)

      try {
        console.log(`Fetching channel ${channelId}...`)
        const startChannel = Date.now()
        const channel = await client.channels.fetch(channelId) as TextChannel
        console.log(`Channel fetch took ${Date.now() - startChannel}ms`)

        if (!channel) {
          console.log('Channel not found')
          clearTimeout(timeout)
          client.destroy()
          resolve()
          return
        }

        console.log(`Fetching pinned messages...`)
        const startPinned = Date.now()
        const pinned = await channel.messages.fetchPinned(false)
        console.log(`✅ fetchPinned took ${Date.now() - startPinned}ms`)
        console.log(`Found ${pinned.size} pinned messages`)
      } catch (e: any) {
        console.log('🚨 Error:', e.message)
        if (e.status === 429) {
          console.log('Rate limited! Retry after:', e.retryAfter)
        }
      }

      clearTimeout(timeout)
      client.destroy()
      resolve()
    })

    client.login(token).catch(e => {
      console.log('Login error:', e.message)
      clearTimeout(timeout)
      resolve()
    })
  })
}

async function main() {
  // Get channel ID from args or use a test channel
  const channelId = process.argv[2]
  if (!channelId) {
    console.log('Usage: npx ts-node test-429.ts <channel_id>')
    console.log('  e.g.: npx ts-node test-429.ts 1234567890')
    process.exit(1)
  }

  // Read token
  const token = fs.readFileSync('discord_token', 'utf8').trim()
  console.log('Token loaded (first 10 chars):', token.substring(0, 10) + '...')
  console.log('Testing channel:', channelId)

  // Test both methods
  await testWithCurl(token, channelId)
  await testWithDiscordJS(token, channelId)

  console.log('\n=== Done ===')
}

main()
