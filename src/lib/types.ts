export type Sport = 'Soccer' | 'Lacrosse' | (string & {})
export type CompetitionLevel = 'High School' | 'College' | 'Club'
export type FeedPlatform = 'RefQuest' | 'DragonFly' | (string & {})

export type GameStatus = 'Scheduled' | 'Played' | 'Paid / Complete' | 'Canceled'
export type EventType = 'Game' | 'Block' | 'Admin' | 'Travel'

export type ExpenseCategory =
  | 'Mileage' | 'Gear' | 'Uniform' | 'Dues/Registration'
  | 'Tolls' | 'Parking' | 'Training' | 'Meals' | 'Lodging'
  | 'Supplies' | 'Phone/App' | 'Other'

export type RequirementStatus = 'Not Started' | 'In Progress' | 'Complete' | 'Waived' | 'Overdue'

export type SoccerRole = 'Center' | 'AR' | '4th' | 'Dual' | 'Mentor'
export type LacrosseRole = 'Lead' | 'Field Judge' | 'Alternate' | 'Mentor'
export type Role = SoccerRole | LacrosseRole | (string & {})
export type MileageOrigin = 'home' | 'other'

export interface Settings {
  homeAddress: string
  homeAddressPlaceId?: string
  homeAddressLatitude?: number
  homeAddressLongitude?: number
  otherWorkAddress?: string
  otherWorkAddressPlaceId?: string
  otherWorkAddressLatitude?: number
  otherWorkAddressLongitude?: number
  defaultTimezone?: string
  /** Legacy, unscoped; never used for estimates. */
  taxMileageRateCents?: number
  /** Null records acknowledgement of an official rate; a number is a custom rate. */
  taxMileageRatesByYear?: Record<string, number | null>
  weeklyGamesEmailEnabled?: boolean
  onboardingCompletedAt?: string
  trackedSports: string[]
  showGamePlatformChips?: boolean
  assigningPlatforms: string[]
  leagues: string[]
}

export interface Game {
  id: string
  sport: Sport
  competitionLevel: CompetitionLevel

  league?: string
  levelDetail?: string
  gameDate: string
  startTime?: string
  timezone?: string

  locationAddress: string
  distanceMiles?: number
  roundtripMiles?: number
  mileageOrigin?: MileageOrigin

  role?: Role
  status: GameStatus
  gameFee?: number
  paidConfirmed: boolean
  paidDate?: string

  homeTeam?: string
  awayTeam?: string
  notes?: string

  platformConfirmations: Record<string, boolean>

  calendarEventId?: string
  createdAt: string
  updatedAt: string
}

export interface CalendarEvent {
  id: string
  eventType: EventType
  title: string
  start: string
  end: string
  allDay: boolean
  timezone: string
  locationAddress?: string
  notes?: string
  source: 'Manual' | 'CSV Import'
  externalRef?: string
  status: 'Scheduled' | 'Canceled'
  linkedGameId?: string

  platformConfirmations: Record<string, boolean>

  createdAt: string
  updatedAt: string
}

export interface Expense {
  id: string
  expenseDate: string
  amount: number
  category: ExpenseCategory
  vendor?: string
  description?: string
  taxDeductible: boolean
  gameId?: string
  miles?: number
  receiptStoragePath?: string
  receiptFileName?: string
  receiptMimeType?: string
  receiptSizeBytes?: number
  notes?: string
  createdAt: string
  updatedAt: string
}

export interface RequirementDefinition {
  id: string
  name: string
  governingBody?: string
  sport?: Sport | 'Any'
  competitionLevel?: CompetitionLevel | 'Any'
  frequency: 'Season' | 'Annual' | 'One-time'
  requiredCount?: number
  evidenceType: 'None' | 'Attendance' | 'PassFail' | 'Document' | 'Score' | 'Text'
  notes?: string
  createdAt: string
  updatedAt: string
}

export interface RequirementInstance {
  id: string
  definitionId: string
  seasonName?: string
  year?: number
  dueDate?: string
  status: RequirementStatus
  completedDate?: string
  completionNotes?: string
  createdAt: string
  updatedAt: string
}

export interface RequirementActivity {
  id: string
  instanceId: string
  activityDate: string
  quantity: number
  result?: string
  evidenceLink?: string
  evidenceStoragePath?: string
  evidenceFileName?: string
  evidenceMimeType?: string
  evidenceSizeBytes?: number
  notes?: string
  createdAt: string
  updatedAt: string
}

export interface CsvImport {
  id: string
  importType: 'Games' | 'Blocks'
  fileName: string
  importedAt: string
  rowCount: number
  notes?: string
}

export interface CsvImportRow {
  id: string
  importId: string
  rowNumber: number
  rawJson: Record<string, any>
  status: 'Imported' | 'Skipped' | 'Error'
  errorMessage?: string
  createdCalendarEventId?: string
  createdGameId?: string
}

export interface CalendarFeed {
  id: string
  platform: FeedPlatform
  name: string
  enabled: boolean
  sport?: Sport
  defaultLeague?: string
  importStartDate?: string
  lastSyncedAt?: string
  createdAt: string
  updatedAt: string
  maskedFeedUrl?: string
}

export interface SyncIcsResult {
  startedAt?: string
  finishedAt?: string
  durationMs?: number
  feedsSynced?: number
  createdEvents: number
  updatedEvents: number
  createdGames: number
  updatedGames: number
  autoMileageUpdatedGames?: number
  staleCanceledEvents?: number
  staleCanceledGames?: number
  errors: string[]
  jobsQueued?: number
  jobsClaimed?: number
  jobsCompleted?: number
  jobsRequeued?: number
  jobsFailed?: number
  queueErrors?: string[]
  queueUnavailable?: string
  feedResults?: Array<{
    feedId: string
    feedName: string
    platform: string
    status: 'success' | 'partial' | 'failed'
    attempts: number
    startedAt: string
    finishedAt: string
    durationMs: number
    createdEvents: number
    updatedEvents: number
    createdGames: number
    updatedGames: number
    autoMileageUpdatedGames?: number
    staleCanceledEvents?: number
    staleCanceledGames?: number
    errors: string[]
  }>
  diagnostics?: {
    existingRefMatches: number
    manualMatches: number
    createdFromFeed: number
    ambiguousCandidates: number
    missingFromFeed?: number
    samples: Array<{
      feedName: string
      action: 'matched-existing' | 'matched-manual' | 'created-new' | 'ambiguous' | 'missing-from-feed'
      summary: string
      score?: number
      competingScore?: number
      reason?: string
    }>
  }
}

export interface CalendarFeedSyncRun {
  id: string
  feedId?: string
  feedName: string
  platform: string
  trigger: 'manual' | 'scheduled' | string
  status: 'success' | 'partial' | 'failed'
  startedAt: string
  finishedAt: string
  durationMs: number
  attempts: number
  createdEvents: number
  updatedEvents: number
  createdGames: number
  updatedGames: number
  errors: string[]
}

export interface CalendarSyncJob {
  id: string
  userId: string
  feedId: string
  feedName: string
  platform: string
  trigger: 'manual' | 'scheduled' | string
  status: 'queued' | 'running' | 'succeeded' | 'partial' | 'failed' | string
  attempts: number
  maxAttempts: number
  runAfter: string
  leaseExpiresAt?: string
  startedAt?: string
  finishedAt?: string
  lastError?: string
  result?: unknown
  createdAt: string
  updatedAt: string
}

export interface DB {
  settings: Settings
  games: Game[]
  calendarEvents: CalendarEvent[]
  expenses: Expense[]
  requirementDefinitions: RequirementDefinition[]
  requirementInstances: RequirementInstance[]
  requirementActivities: RequirementActivity[]
  csvImports: CsvImport[]
  csvImportRows: CsvImportRow[]
}
