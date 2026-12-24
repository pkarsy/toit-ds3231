import ds3231 show AlarmSpec
import expect show *

/** Tests $AlarmSpec.with. Doesn't need a DS3231. */
main:
  // Fields that aren't given and match any value must stay like this.
  check AlarmSpec.every-second AlarmSpec.every-second.with
  check (AlarmSpec.every-minute --seconds=10)
      (AlarmSpec.every-minute --seconds=30).with --second=10
  check (AlarmSpec.every-hour --minute=5 --second=0)
      (AlarmSpec.every-hour --minute=30).with --minute=5
  check (AlarmSpec.every-day --hour=7 --minute=30)
      (AlarmSpec.every-hour --minute=30).with --hour=7

  // Fields that aren't given are kept.
  weekly := AlarmSpec.weekly --day-of-week=AlarmSpec.TUESDAY --hour=7 --minute=30
  check weekly weekly.with
  check (AlarmSpec.weekly --day-of-week=AlarmSpec.TUESDAY --hour=0 --minute=30) (weekly.with --hour=0)
  check (AlarmSpec.weekly --day-of-week=AlarmSpec.SUNDAY --hour=7 --minute=30)
      weekly.with --day=AlarmSpec.SUNDAY
  check (AlarmSpec.monthly --day-of-month=2 --hour=7 --minute=30) (weekly.with --no-weekly)

check expected/AlarmSpec actual/AlarmSpec -> none:
  expect-equals expected.to-byte-array actual.to-byte-array
