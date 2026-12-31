/*
 * Bumps one package of this tap to the latest full release of its repository, or to the tag given as the second
 * argument: `skribly-agent` (Casks/skribly-agent.rb, the SHA-256 of both macOS zips from the release's SHA256SUMS.txt)
 * or `agent-skills` (Formula/agent-skills.rb, the SHA-256 of the source archive of the tag, counted here). It only
 * rewrites the version and the hashes. Prints "unchanged" or the new version; with --hash it changes nothing and prints
 * the SHA-256 of the file as it is, so the workflow can publish exactly the file that passed the trial. Usage:
 * node scripts/bump.mjs <skribly-agent|agent-skills> [v1.2.3|--hash]. Zero dependencies, Node 20 or later. GITHUB_TOKEN
 * is used for the GitHub API when set.
 */
import { createHash } from 'node:crypto'
import { readFileSync, writeFileSync } from 'node:fs'
import { pathToFileURL } from 'node:url'

const agent = { 'user-agent': 'skribly-homebrew-tap' }

async function download(url) {
  const response = await fetch(url, { headers: agent })
  if (!response.ok) throw new Error(`cannot read ${url}: ${response.status}`)
  return Buffer.from(await response.arrayBuffer())
}

export function hashOf(sums, name) {
  const line = sums.split('\n').find((row) => row.trim().split(/\s+/)[1] === name)
  const hash = line?.trim().split(/\s+/)[0] ?? ''
  if (!/^[0-9a-f]{64}$/.test(hash)) throw new Error(`SHA256SUMS.txt has no SHA-256 for ${name}`)
  return hash
}

function put(text, pattern, value) {
  if (!pattern.test(text)) throw new Error(`the file has no line like ${pattern}`)
  return text.replace(pattern, value)
}

export const packages = {
  'skribly-agent': {
    file: 'Casks/skribly-agent.rb',
    repo: 'skribly/agent',
    async write(before, version, tag) {
      const sums = String(await download(`https://github.com/skribly/agent/releases/download/${tag}/SHA256SUMS.txt`))
      const sha = (arch) => hashOf(sums, `Skribly-${version}-${arch}-mac.zip`)
      const versioned = put(before, /^ {2}version "[^"]+"$/m, `  version "${version}"`)
      const arm = put(versioned, /sha256 arm: +"[0-9a-f]{64}",/, `sha256 arm:   "${sha('arm64')}",`)
      return put(arm, /intel: "[0-9a-f]{64}"/, `intel: "${sha('x64')}"`)
    }
  },
  'agent-skills': {
    file: 'Formula/agent-skills.rb',
    repo: 'skribly/agent-skills',
    async write(before, version, tag) {
      const url = `https://github.com/skribly/agent-skills/archive/refs/tags/${tag}.tar.gz`
      const sha = sha256(await download(url))
      const moved = put(before, /^ {2}url "[^"]+"$/m, `  url "${url}"`)
      return put(moved, /^ {2}sha256 "[0-9a-f]{64}"$/m, `  sha256 "${sha}"`)
    }
  }
}

const sha256 = (bytes) => createHash('sha256').update(bytes).digest('hex')

function choose(name) {
  if (Object.hasOwn(packages, name ?? '')) return packages[name]
  throw new Error(`usage: node scripts/bump.mjs <${Object.keys(packages).join('|')}> [v1.2.3|--hash]`)
}

const fileOf = ({ file }) => new URL(`../${file}`, import.meta.url)

export async function bump(name, tag) {
  const chosen = choose(name)
  const headers = { ...agent, accept: 'application/vnd.github+json' }
  if (process.env.GITHUB_TOKEN) headers.authorization = `Bearer ${process.env.GITHUB_TOKEN}`
  const api = `https://api.github.com/repos/${chosen.repo}/releases/${tag ? `tags/${tag}` : 'latest'}`
  const release = await (await fetch(api, { headers })).json()
  if (!release.tag_name || release.draft || release.prerelease) throw new Error(`no full release at ${api}`)
  if (!/^v\d+\.\d+\.\d+$/.test(release.tag_name)) throw new Error(`unexpected tag ${release.tag_name}`)
  const version = release.tag_name.slice(1)
  const file = fileOf(chosen)
  const before = readFileSync(file, 'utf8')
  const after = await chosen.write(before, version, release.tag_name)
  if (after === before) return 'unchanged'
  writeFileSync(file, after)
  return version
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const [name, tag] = process.argv.slice(2)
  const result = tag === '--hash' ? sha256(readFileSync(fileOf(choose(name)))) : await bump(name, tag || undefined)
  process.stdout.write(`${result}\n`)
}
