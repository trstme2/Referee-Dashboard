import { readFile } from 'node:fs/promises'
import { expect, test, type Page } from '@playwright/test'

const dates = ['2025-12-31', '2026-06-30', '2026-07-01', '2026-12-31', '2027-01-01', '2099-01-01']

async function seedTaxRecords(page: Page, legacyRate?: number) {
  await page.clock.setFixedTime(new Date('2027-01-01T12:00:00Z'))
  await page.addInitScript(({ dates, legacyRate }) => {
    const key = 'referee_dashboard_db_v4_local'
    if (localStorage.getItem(key)) return
    localStorage.setItem(key, JSON.stringify({
      settings: {
        homeAddress: 'Fixture, Columbus, OH',
        homeAddressPlaceId: 'fixture-place',
        defaultTimezone: 'America/New_York',
        trackedSports: [], assigningPlatforms: [], leagues: [],
        taxMileageRateCents: legacyRate,
      },
      games: dates.map((gameDate) => ({
        id: gameDate, sport: 'Soccer', competitionLevel: 'High School',
        gameDate, status: 'Scheduled', roundtripMiles: 100, platformConfirmations: {},
        createdAt: gameDate, updatedAt: gameDate,
      })),
      calendarEvents: [], expenses: [], requirementDefinitions: [], requirementInstances: [],
      requirementActivities: [], csvImports: [], csvImportRows: [],
    }))
  }, { dates, legacyRate })
}

async function mileageCsv(page: Page, year: string) {
  const downloadPromise = page.waitForEvent('download')
  await page.getByRole('button', { name: 'Export Mileage CSV' }).click()
  const download = await downloadPromise
  expect(download.suggestedFilename()).toBe(`tax-mileage-${year}.csv`)
  return readFile(await download.path(), 'utf8')
}

for (const legacyRate of [undefined, 76]) {
  test(`rollover preserves official dates and blanks 2027 (legacy rate: ${legacyRate})`, async ({ page }) => {
    await seedTaxRecords(page, legacyRate)
    await page.goto('/tax')
    const year = page.getByRole('spinbutton', { name: 'Tax year' })
    await expect(year).toHaveValue('2027')
    await expect(page.getByText('Unavailable', { exact: true })).toBeVisible()
    await expect(page.getByRole('button', { name: 'Save custom rate for this year' })).toBeDisabled()
    expect(await mileageCsv(page, '2027')).toContain('2027-01-01,Soccer High School,100,,Rate unavailable for 2027-01-01,,2027-01-01')

    await year.fill('2026')
    const csv2026 = await mileageCsv(page, '2026')
    expect(csv2026).toContain('2026-06-30,Soccer High School,100,72.5,"IRS business rate: Jan. 1-Jun. 30, 2026",72.5')
    expect(csv2026).toContain('2026-07-01,Soccer High School,100,76,"IRS business rate: Jul. 1-Dec. 31, 2026",76')
    expect(csv2026).toContain('2026-12-31,Soccer High School,100,76,"IRS business rate: Jul. 1-Dec. 31, 2026",76')
    await expect(page.getByText('$224.50', { exact: true })).toBeVisible()
    await page.getByRole('button', { name: 'Confirm IRS mileage rates' }).click()
    await expect(page.getByText('IRS rates confirmed for 2026.')).toBeVisible()

    await year.fill('2027')
    await expect(page.getByText('Unavailable', { exact: true })).toBeVisible()
    expect(await mileageCsv(page, '2027')).toContain('100,,Rate unavailable for 2027-01-01,,')

    await year.fill('2025')
    expect(await mileageCsv(page, '2025')).toContain('100,70,IRS business rate: 2025,70,')
    await year.fill('2026')
    await expect(page.getByText('IRS rates confirmed for 2026.')).toBeVisible()
  })
}

test('custom mileage rate must be saved, stays in its year, and can be removed', async ({ page }) => {
  await seedTaxRecords(page, 76)
  await page.goto('/tax')
  await page.getByRole('spinbutton', { name: 'Tax year' }).fill('2099')
  const rate = page.getByRole('spinbutton', { name: 'Optional custom rate (cents per mile)' })
  await expect(rate).toHaveValue('')
  await rate.fill('80')
  expect(await mileageCsv(page, '2099')).toContain('100,,Rate unavailable for 2099-01-01,,')
  await page.getByRole('button', { name: 'Save custom rate for this year' }).click()
  await expect(page.getByText('Custom rate saved for 2099 only (not an IRS rate).')).toBeVisible()
  expect(await mileageCsv(page, '2099')).toContain('100,80,Custom rate for 2099 (not an IRS rate),80,')

  await page.reload()
  const year = page.getByRole('spinbutton', { name: 'Tax year' })
  await expect(year).toHaveValue('2027')
  expect(await mileageCsv(page, '2027')).toContain('100,,Rate unavailable for 2027-01-01,,')
  await year.fill('2099')
  await expect(rate).toHaveValue('80')
  await page.getByRole('button', { name: 'Remove custom rate' }).click()
  await expect(rate).toHaveValue('')
  expect(await mileageCsv(page, '2099')).toContain('100,,Rate unavailable for 2099-01-01,,')
})
