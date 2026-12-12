// SPDX-License-Identifier: GPL-3.0-only
// From Q-SYS Icons. Adapted for this plugin on 2026-12-12. See NOTICE.

import { ACCENT, PRIMARY, n, clip } from './svg.js'

const path = (data, extra = '') => `<path d="${data}" ${extra}/>`
const line = (x1, y1, x2, y2, extra = '') => (
  `<line x1="${n(x1)}" y1="${n(y1)}" x2="${n(x2)}" y2="${n(y2)}" ${extra}/>`
)
const rect = (x, y, w, h, radius, extra = '') => (
  `<rect x="${n(x)}" y="${n(y)}" width="${n(w)}" height="${n(h)}" rx="${n(radius)}" ${extra}/>`
)
const circle = (x, y, radius, extra = '') => (
  `<circle cx="${n(x)}" cy="${n(y)}" r="${n(radius)}" ${extra}/>`
)
const opacity = (value) => `opacity="${n(clip(value))}"`
const filled = (color) => `fill="${color}" stroke="none"`
const accent = `stroke="${ACCENT}"`

function blind(open) {
  const drop = 29 * (1 - open)
  let slats = ''
  for (let i = 0; i < 7; i += 1) {
    const start = 4 * i
    const height = Math.min(2.6, drop - start)
    if (height > 0) slats += rect(9.5, 13 + start, 25, height, 0.4, filled(PRIMARY))
  }
  const rail = 'stroke-width="__UCI_WIDTH_0.54__"'
  return rect(5, 5, 38, 38, 0.15, rail) +
    line(9.5, 12, 9.5, 41, `${rail} ${opacity(0.78)}`) + line(34.5, 12, 34.5, 41, `${rail} ${opacity(0.78)}`) +
    slats + rect(7, 8.5, 30, 5, 1.5, filled(PRIMARY)) +
    line(38.5, 14, 38.5, 27.5 - 4 * open, `${rail} ${accent}`) +
    rect(37, 27.5 - 4 * open, 3, 5, 1.1, `${rail} ${accent}`)
}

function light(level) {
  const bulb = 'M18 33v-3.8c0-2.1-1.3-3.1-2.5-4.5A10.7 10.7 0 0 1 13 17.8a11 11 0 0 1 22 0c0 2.7-.9 5-2.5 6.9-1.2 1.4-2.5 2.4-2.5 4.5V33z'
  return path(bulb) + path(bulb, `${filled(ACCENT)} ${opacity(level * 0.74)}`) +
    line(18.5, 36.5, 29.5, 36.5) + path('M21 40h6') +
    `<g ${accent} ${opacity(level)}>` +
    line(24, 1.8, 24, 1.8 + 3 * level) +
    line(7.7, 8, 7.7 + 2.4 * level, 8 + 2.4 * level) +
    line(40.3, 8, 40.3 - 2.4 * level, 8 + 2.4 * level) +
    line(5.8, 18, 5.8 + 3.7 * level, 18) +
    line(42.2, 18, 42.2 - 3.7 * level, 18) + '</g>'
}

function loading(phase) {
  const phaseAngle = 360 * phase
  const ticks = Array.from({ length: 12 }, (_, i) => {
    const angle = i * Math.PI / 6
    const width = i > 8 ? 3.4 : 2.1
    const color = i === 11 ? ACCENT : PRIMARY
    return line(24 + 12 * Math.sin(angle), 24 - 12 * Math.cos(angle),
      24 + 17 * Math.sin(angle), 24 - 17 * Math.cos(angle),
      `stroke="${color}" stroke-width="${width}" ${opacity(0.16 + i * 0.076)}`)
  }).join('')
  return `<g transform="rotate(${n(phaseAngle)} 24 24)">${ticks}</g>`
}

function speaker(level) {
  return path('M7 19h7l10-8v26l-10-8H7z') +
    path('M29 19c2 2 2 8 0 10', `${accent} ${opacity(level * 5)}`) +
    path('M34 15c4 4 4 14 0 18', `${accent} ${opacity((level - 0.3) * 4)}`) +
    path('M39 11c6.5 7 6.5 19 0 26', `${accent} ${opacity((level - 0.62) * 3)}`) +
    path('m32 21 6 6m0-6-6 6', opacity(1 - 7 * level))
}

function mic(level) {
  return rect(19, 6, 10, 22, 5) +
    rect(20.5, 7.5, 7, 19, 3.5, `${filled(ACCENT)} ${opacity(0.62 * level)}`) +
    path('M14 23v2a10 10 0 0 0 20 0v-2M24 35v7m-6 0h12') +
    line(8, 8, 40, 40, opacity(1 - level))
}

function fan(phase) {
  return circle(24, 24, 19, opacity(0.45)) +
    `<g transform="rotate(${n(360 * phase)} 24 24)">` +
    [0, 90, 180, 270].map((angle) =>
      `<g transform="rotate(${angle} 24 24)">${path('M23 19c-5-6-3-11 1-11 6 0 7 7 3 12z', angle === 0 ? accent : '')}</g>`
    ).join('') + '</g>' + circle(24, 24, 3.1)
}

function projector(level) {
  return rect(5, 15, 38, 18, 4) + circle(32, 24, 5.5) + circle(32, 24, 3.5, `${filled(ACCENT)} ${opacity(level)}`) +
    line(10, 21, 17, 21) + line(10, 25, 14, 25) + line(9, 33, 9, 36) + line(39, 33, 39, 36) +
    path('M36 11l2-3m2 5 4-1m-10-2V6', `${accent} ${opacity(level)}`)
}

function playback(level) {
  return rect(5, 10, 38, 28, 5) +
    path('M19 17v14l12-7z', `${accent} ${opacity(1 - level)}`) +
    rect(18, 17, 4, 14, 1, `${filled(ACCENT)} ${opacity(level)}`) +
    rect(26, 17, 4, 14, 1, `${filled(ACCENT)} ${opacity(level)}`)
}

function screen(level) {
  const bottom = 15 + level * 21
  return rect(5, 10, 38, 5, 2, filled(PRIMARY)) +
    rect(9, 15, 30, bottom - 14.5, 0, `${filled(PRIMARY)} ${opacity(level * 0.26)}`) +
    path(`M9 15v${n(bottom - 15)}h30V15`) + line(7, bottom, 41, bottom, accent) +
    line(24, bottom, 24, bottom + 3)
}

function progressBar(level) {
  return rect(5, 18, 38, 12, 6) + rect(8, 21, level * 32, 6, 3, filled(ACCENT))
}

function network(level) {
  return path('M24 16v9m-13 4v-4h26v4m-13 0v-4') + circle(24, 11, 4, `${accent} ${opacity(0.32 + level * 0.68)}`) +
    [11, 24, 37].map((x, i) => circle(x, 34, 4, level > i * 0.25 ? accent : '')).join('')
}

function power(level) {
  return path('M16 11a16 16 0 1 0 16 0') + line(24, 4, 24, 23) +
    path('M16 11a16 16 0 1 0 16 0', `${accent} ${opacity(level)}`) +
    line(24, 4, 24, 23, `${accent} ${opacity(level)}`)
}

export const PRESETS = [
  { id: 'shade', name: 'Blinds', query: 'cortina blind shade roller fechamento abertura janela', draw: blind, phase: 0.5 },
  { id: 'light', name: 'Lighting', query: 'luz lighting dimmer lâmpada light dim luz dimerizando', draw: light, phase: 0.65 },
  { id: 'loading', name: 'Loading', query: 'loading spinner espera atualizar andamento', draw: loading, phase: 0, cycle: 'rotate', hideWhenStopped: true },
  { id: 'volume', name: 'Volume', query: 'áudio audio sound nível alto falante speaker volume mute', draw: speaker, phase: 0.6 },
  { id: 'mic', name: 'Microphone', query: 'mic microfone mute mudo áudio audio unmute', draw: mic, phase: 1 },
  { id: 'fan', name: 'Fan', query: 'fan ventilador climatização ar hvac refrigeração', draw: fan, phase: 0, cycle: 'rotate' },
  { id: 'projector', name: 'Projector', query: 'projector apresentação vídeo standby video', draw: projector, phase: 1 },
  { id: 'playback', name: 'Playback', query: 'play pause vídeo áudio player mídia media', draw: playback, phase: 0 },
  { id: 'screen', name: 'Retractable Screen', query: 'projection tela screen projetor sobe desce', draw: screen, phase: 0.75 },
  { id: 'progress', name: 'Progress', query: 'progress barra andamento download instalação', draw: progressBar, phase: 0.55 },
  { id: 'network', name: 'Network', query: 'network ethernet lan wifi dados dante conexão online offline', draw: network, phase: 1 },
  { id: 'power', name: 'Power', query: 'power on off ligar desligar sistema', draw: power, phase: 1 },
]
