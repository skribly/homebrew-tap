/*
 * Bumps Casks/skribly-agent.rb to the latest full release of skribly/agent (or the tag given as the first
 * argument): reads the release through the public GitHub API, takes the SHA-256 of both macOS zips from the
 * release's SHA256SUMS.txt and rewrites the version and sha256 lines. Prints "unchanged" or the new version.
 * Usage: node scripts/bump.mjs [v1.2.3]. Zero dependencies, Node 20 or later. GITHUB_TOKEN is used when set.
 */
import { readFileSync, writeFileSync } from 'node:fs'

const repo = 'skribly/agent'
const cask = new URL('../Casks/skribly-agent.rb', import.meta.url)
const headers = { accept: 'application/vnd.github+json', 'user-agent': 'skribly-homebrew-tap' }
if (process.env.GITHUB_TOKEN) headers.authorization = `Bearer ${process.env.GITHUB_TOKEN}`

const tag = process.argv[2]
const api = `https://api.github.com/repos/${repo}/releases/${tag ? `tags/${tag}` : 'latest'}`
const release = await (await fetch(api, { headers })).json()
if (!release.tag_name || release.draft || release.prerelease) throw new Error(`no full release at ${api}`)
const version = release.tag_name.replace(/^v/, '')
if (!/^\d+\.\d+\.\d+$/.test(version)) throw new Error(`unexpected tag ${release.tag_name}`)

const sumsUrl = `https://github.com/${repo}/releases/download/${release.tag_name}/SHA256SUMS.txt`
const response = await fetch(sumsUrl, { headers: { 'user-agent': headers['user-agent'] } })
if (!response.ok) throw new Error(`cannot read ${sumsUrl}: ${response.status}`)
const sums = new Map(
  (await response.text())
    .split('\n')
    .map((line) => line.trim().split(/\s+/))
    .filter((parts) => parts.length === 2)
    .map(([hash, name]) => [name, hash])
)
const sha = (arch) => {
  const name = `Skribly-${version}-${arch}-mac.zip`
  const hash = sums.get(name)
  if (!/^[0-9a-f]{64}$/.test(hash ?? '')) throw new Error(`SHA256SUMS.txt has no SHA-256 for ${name}`)
  return hash
}
const arm = sha('arm64')
const intel = sha('x64')

const before = readFileSync(cask, 'utf8')
const after = before
  .replace(/^  version "[^"]+"$/m, `  version "${version}"`)
  .replace(/sha256 arm: +"[0-9a-f]{64}",/, `sha256 arm:   "${arm}",`)
  .replace(/intel: "[0-9a-f]{64}"/, `intel: "${intel}"`)
if (after === before) {
  process.stdout.write('unchanged\n')
} else {
  writeFileSync(cask, after)
  process.stdout.write(`${version}\n`)
}
