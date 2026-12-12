import { describe, expect, it } from 'vitest'
import {
  hasSplitMileageRates,
  mileageRateForDate,
  mileageExportValues,
  readMileageRatesByYear,
  mileageRatesForYear,
  mileageRateSummary,
  suggestedMileageRateCents,
} from './mileageRates'

describe('mileageRates', () => {
  it('uses the first 2026 rate through June 30', () => {
    expect(mileageRateForDate('2026-06-30')?.rateCents).toBe(72.5)
  })

  it('uses the second 2026 rate starting July 1', () => {
    expect(mileageRateForDate('2026-07-01')?.rateCents).toBe(76)
  })

  it('keeps single-rate years as one period', () => {
    expect(mileageRatesForYear('2025')).toHaveLength(1)
    expect(mileageRateForDate('2025-10-15')?.rateCents).toBe(70)
  })

  it('identifies 2026 as a split-rate year', () => {
    expect(hasSplitMileageRates('2026')).toBe(true)
    expect(suggestedMileageRateCents('2026')).toBe(76)
  })

  it('summarizes split-rate years for user-facing copy', () => {
    expect(mileageRateSummary('2026')).toContain('72.5 cents')
    expect(mileageRateSummary('2026')).toContain('76 cents')
  })
})

describe('mileage export year boundaries', () => {
  it.each([
    ['2026-06-30', 72.5],
    ['2026-07-01', 76],
    ['2026-12-31', 76],
    ['2025-01-01', 70],
  ])('uses the official rate for %s', (date, rate) => {
    expect(mileageExportValues(date, 100, { 2026: 99, 2027: 88 })).toMatchObject({
      rateCents: rate,
      estimatedStandardMileageAmount: rate,
    })
  })

  it('has no fallback estimate for an unconfigured year', () => {
    expect(suggestedMileageRateCents('2099')).toBeUndefined()
    expect(mileageExportValues('2099-01-01', 100, { 2026: 76 })).toEqual({
      rateCents: null,
      ratePeriod: 'Rate unavailable for 2099-01-01',
      estimatedStandardMileageAmount: null,
    })
  })

  it('uses only an explicitly scoped custom rate and preserves a valid zero', () => {
    expect(mileageExportValues('2099-01-01', 100, { 2099: 0 })).toEqual({
      rateCents: 0,
      ratePeriod: 'Custom rate for 2099 (not an IRS rate)',
      estimatedStandardMileageAmount: 0,
    })
    expect(mileageExportValues('2098-12-31', 100, { 2099: 0 }).rateCents).toBeNull()
  })

  it('reads only valid year keys and numeric or confirmation values', () => {
    expect(readMileageRatesByYear({ 2026: null, 2027: 76, 2028: -1, 2029: '76', unrelated: 2 }))
      .toEqual({ 2026: null, 2027: 76 })
    expect(readMileageRatesByYear([76])).toEqual({})
  })
})
