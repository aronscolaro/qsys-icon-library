// SPDX-License-Identifier: GPL-3.0-only
// From Q-SYS Icons. Reduced to the build helpers on 2026-12-12. See NOTICE.

export const PRIMARY = '__UCI_PRIMARY__'
export const ACCENT = '__UCI_ACCENT__'
export const clip = (number, low = 0, high = 1) => Math.max(low, Math.min(high, number))
export const n = (number) => Number(number.toFixed(3))
