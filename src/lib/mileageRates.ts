export type MileageRatePeriod = {
  start: string
  end: string
  rateCents: number
  label: string
}

export const IRS_BUSINESS_MILEAGE_RATE_PERIODS: MileageRatePeriod[] = [
  {
    start: '2026-01-01',
    end: '2026-06-30',
    rateCents: 72.5,
    label: 'Jan. 1-Jun. 30, 2026',
  },
  {
    start: '2026-07-01',
    end: '2026-12-31',
    rateCents: 76,
    label: 'Jul. 1-Dec. 31, 2026',
  },
  {
    start: '2025-01-01',
    end: '2025-12-31',
    rateCents: 70,
    label: '2025',
  },
  {
    start: '2024-01-01',
    end: '2024-12-31',
    rateCents: 67,
    label: '2024',
  },
  {
    start: '2023-01-01',
    end: '2023-12-31',
    rateCents: 65.5,
    label: '2023',
  },
]

export function mileageRatesForYear(year: string): MileageRatePeriod[] {
  return IRS_BUSINESS_MILEAGE_RATE_PERIODS.filter((period) => period.start.slice(0, 4) === year || period.end.slice(0, 4) === year)
}

export function mileageRateForDate(date: string): MileageRatePeriod | undefined {
  return IRS_BUSINESS_MILEAGE_RATE_PERIODS.find((period) => date >= period.start && date <= period.end)
}

export function hasSplitMileageRates(year: string): boolean {
  return mileageRatesForYear(year).length > 1
}

export function suggestedMileageRateCents(year: string): number | undefined {
  const rates = mileageRatesForYear(year)
  return rates.at(-1)?.rateCents
}

export function mileageRateSummary(year: string): string {
  const rates = mileageRatesForYear(year)
  if (rates.length === 0) return `No configured IRS business mileage rate is available for ${year}.`
  if (rates.length === 1) return `IRS business rate for ${year}: ${rates[0].rateCents} cents per mile.`
  const summary = rates.map((rate) => `${rate.rateCents} cents ${rate.label}`).join('; ')
  return `IRS business rates for ${year}: ${summary}.`
}

export type MileageRatesByYear = Record<string, number | null>

export function isMileageTaxYear(year: string): boolean {
  return /^[0-9]{4}$/.test(year) && Number(year) >= 2000 && Number(year) <= 2100
}

export function isMileageRateCents(value: unknown): value is number {
  return typeof value === 'number' && Number.isFinite(value) && value >= 0 && value <= 1000
}

export function readMileageRatesByYear(value: unknown): MileageRatesByYear {
  if (!value || typeof value !== 'object' || Array.isArray(value)) return {}
  return Object.fromEntries(Object.entries(value).filter(([year, rate]) =>
    isMileageTaxYear(year) && (rate === null || isMileageRateCents(rate)),
  ))
}

export function mileageExportValues(
  date: string,
  miles: number,
  ratesByYear?: MileageRatesByYear,
) {
  const official = mileageRateForDate(date)
  const year = date.slice(0, 4)
  const override = ratesByYear?.[year]
  // Never apply a custom rate to a gap in a configured IRS year.
  const custom = mileageRatesForYear(year).length === 0 && isMileageRateCents(override) ? override : undefined
  const rateCents = official?.rateCents ?? custom ?? null
  return {
    rateCents,
    ratePeriod: official ? `IRS business rate: ${official.label}` : custom !== undefined
      ? `Custom rate for ${year} (not an IRS rate)`
      : `Rate unavailable for ${date}`,
    estimatedStandardMileageAmount: rateCents === null ? null : Number(((miles * rateCents) / 100).toFixed(2)),
  }
}
