// SPDX-License-Identifier: GPL-3.0-only
import { mkdir, readFile, writeFile } from 'node:fs/promises'
import { createRequire } from 'node:module'
import { PRESETS } from './src/presets.js'
import { PRIMARY, n } from './src/svg.js'

const require = createRequire(import.meta.url)
const catalog = require('@iconify-json/lucide/icons.json')
const frameCount = 21

function luaText(value) {
  let delimiter = '='
  while (value.includes(`]${delimiter}]`)) delimiter += '='
  return `[${delimiter}[${value}]${delimiter}]`
}

function searchText(value) {
  return value.toLowerCase().normalize('NFD').replace(/\p{Diacritic}/gu, '').replace(/[^a-z0-9]+/g, ' ').trim()
}

const aliases = new Map()
for (const [alias, info] of Object.entries(catalog.aliases ?? {})) {
  if (!info.rotate && !info.hFlip && !info.vFlip) {
    const names = aliases.get(info.parent) ?? []
    names.push(alias)
    aliases.set(info.parent, names)
  }
}

function catalogRow([id, icon]) {
  const width = icon.width ?? catalog.width ?? 24
  const height = icon.height ?? catalog.height ?? 24
  const scale = 36 / Math.max(width, height)
  const offsetX = n((48 - width * scale) / 2)
  const offsetY = n((48 - height * scale) / 2)
  const body = icon.body.replaceAll('currentColor', PRIMARY)
    .replaceAll('stroke-width="2"', `stroke-width="__UCI_WIDTH_${n(1 / scale)}__"`)
  const art = `<g transform="translate(${offsetX} ${offsetY})"><g transform="scale(${n(scale)})">${body}</g></g>`
  const title = id.replaceAll('-', ' ').replace(/^./, (letter) => letter.toUpperCase())
  const words = searchText([id, ...(aliases.get(id) ?? [])].join(' '))
  return `    { id = ${luaText(`lucide:${id}`)}, name = ${luaText(title)}, search = ${luaText(words)}, art = ${luaText(art)} },`
}

function presetRow(preset) {
  const { id, name, query, phase, cycle, hideWhenStopped } = preset
  const frames = Array.from({ length: frameCount }, (_, index) => luaText(preset.draw(index / (frameCount - 1))))
  return [
    `    { id = ${luaText(`av:${id}`)}, name = ${luaText(name)}, search = ${luaText(searchText(`${name} ${query}`))},`,
    `      preview = ${phase}, spin = ${Boolean(cycle)}, hideWhenStopped = ${Boolean(hideWhenStopped)}, frames = {`,
    ...frames.map((frame) => `        ${frame},`),
    '      } },',
  ].join('\n')
}

const [layout, runtime, artworkLicense, sourceLicense, notice] = await Promise.all(
  ['src/layout.lua', 'src/runtime.lua', 'LUCIDE-LICENSE.txt', 'LICENSE', 'NOTICE']
    .map((file) => readFile(new URL(file, import.meta.url), 'utf8'))
)
const stock = Object.entries(catalog.icons).sort(([a], [b]) => a < b ? -1 : a > b ? 1 : 0)
const starters = PRESETS.map(({ id, name }) => `  { id = ${luaText(`av:${id}`)}, name = ${luaText(name)} },`)
const data = [...PRESETS.map(presetRow), ...stock.map(catalogRow)]
const output = [
  '-- Icon Library for Q-SYS. Generated with npm run build.',
  '-- Copyright (C) 2026 Aron Scolaro and contributors.',
  '-- SPDX-License-Identifier: GPL-3.0-only',
  '-- Development attribution: Aron Scolaro. See the notices at the end of this file.',
  '-- Source: https://github.com/aronscolaro/qsys-icon-library',
  `--${luaText(artworkLicense.trim())}`,
  'local STARTERS = {', ...starters, '}',
  `local LIBRARY_SIZE = "${new Intl.NumberFormat('en-US').format(data.length)}"`,
  '',
  layout.trimEnd(),
  '',
  'if Controls then',
  '  local iconData = {', ...data, '  }',
  runtime.trimEnd(),
  'end',
  '',
  `--${luaText(`${notice.trim()}\n\n${sourceLicense.trim()}`)}`,
  '',
].join('\n')

await mkdir(new URL('dist/', import.meta.url), { recursive: true })
await writeFile(new URL('dist/Icon Library.qplug', import.meta.url), output, 'utf8')
console.log(`Icon Library.qplug · ${stock.length} Lucide icons · ${PRESETS.length} AV presets · ${PRESETS.length} slots`)
