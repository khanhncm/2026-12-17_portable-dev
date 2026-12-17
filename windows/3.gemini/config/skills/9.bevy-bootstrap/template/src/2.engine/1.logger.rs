use bevy::log::{BoxedFmtLayer, BoxedLayer};
use bevy::prelude::*;
use std::fmt as stdfmt;
use std::fs::{self, File, OpenOptions};
use std::io::{self, Write};
use std::time::{SystemTime, UNIX_EPOCH};
use tracing::{Event, Level, Subscriber};
use tracing_appender::non_blocking::WorkerGuard;
use tracing_subscriber::fmt;
use tracing_subscriber::fmt::format::Writer;
use tracing_subscriber::fmt::{FmtContext, FormatEvent, FormatFields};
use tracing_subscriber::registry::LookupSpan;
const LOG_DIR: &str = "data/log";
#[derive(Resource)]
struct LogGuard {
  _guard: WorkerGuard,
}
struct NyEventFormat;
impl<S, N> FormatEvent<S, N> for NyEventFormat
where
  S: Subscriber + for<'a> LookupSpan<'a>,
  N: for<'a> FormatFields<'a> + 'static,
{
  fn format_event(
    &self,
    ctx: &FmtContext<'_, S, N>,
    mut writer: Writer<'_>,
    event: &Event<'_>,
  ) -> stdfmt::Result {
    let (_, _, _, h, m, s) = ny_now();
    let meta = event.metadata();
    let level = *meta.level();
    let target = meta.target();
    if level == Level::INFO {
      write!(writer, "  {h:02}-{m:02}-{s:02} {target}: ")?;
    } else {
      write!(writer, "{h:02}-{m:02}-{s:02} {level} {target}: ")?;
    }
    ctx.field_format().format_fields(writer.by_ref(), event)?;
    writeln!(writer)
  }
}
struct NyDailyWriter {
  date: String,
  file: Option<File>,
}
impl NyDailyWriter {
  fn new() -> Self {
    Self { date: String::new(), file: None }
  }
  fn ensure_file(&mut self) -> io::Result<&mut File> {
    let (y, m, d, _, _, _) = ny_now();
    let today = format!("{y:04}-{m:02}-{d:02}");
    if self.date != today || self.file.is_none() {
      let path = format!("{LOG_DIR}/{today}.log");
      let file = OpenOptions::new().create(true).append(true).open(path)?;
      self.date = today;
      self.file = Some(file);
    }
    Ok(self.file.as_mut().expect("log file missing"))
  }
}
impl Write for NyDailyWriter {
  fn write(&mut self, buf: &[u8]) -> io::Result<usize> {
    self.ensure_file()?.write(buf)
  }
  fn flush(&mut self) -> io::Result<()> {
    if let Some(file) = self.file.as_mut() {
      file.flush()?;
    }
    Ok(())
  }
}
fn civil_from_days(z: i64) -> (i64, u32, u32) {
  let z = z + 719_468;
  let era = z.div_euclid(146_097);
  let doe = z.rem_euclid(146_097) as u64;
  let yoe = (doe - doe / 1460 + doe / 36524 - doe / 146_096) / 365;
  let y = yoe as i64 + era * 400;
  let doy = doe - (365 * yoe + yoe / 4 - yoe / 100);
  let mp = (5 * doy + 2) / 153;
  let d = doy - (153 * mp + 2) / 5 + 1;
  let m = if mp < 10 { mp + 3 } else { mp - 9 };
  let y = if m <= 2 { y + 1 } else { y };
  (y, m as u32, d as u32)
}
fn is_us_eastern_dst(days: i64, m: u32, d: u32, h: u32) -> bool {
  if !(3..=11).contains(&m) {
    return false;
  }
  if (4..=10).contains(&m) {
    return true;
  }
  let dow = (days + 4).rem_euclid(7);
  let prev_sun = d as i64 - dow;
  if m == 3 {
    return prev_sun >= 8 && (prev_sun > 8 || dow > 0 || h >= 2);
  }
  prev_sun < 1 || (prev_sun == 1 && dow == 0 && h < 1)
}
fn ny_now() -> (i64, u32, u32, u32, u32, u32) {
  let dur = SystemTime::now().duration_since(UNIX_EPOCH).expect("system clock before epoch");
  let utc = dur.as_secs() as i64;
  let est = utc - 5 * 3600;
  let est_days = est.div_euclid(86_400);
  let est_secs = est.rem_euclid(86_400) as u32;
  let (_, m, d) = civil_from_days(est_days);
  let ny = if is_us_eastern_dst(est_days, m, d, est_secs / 3600) { est + 3600 } else { est };
  let days = ny.div_euclid(86_400);
  let secs = ny.rem_euclid(86_400) as u32;
  let (y, m, d) = civil_from_days(days);
  (y, m, d, secs / 3600, (secs % 3600) / 60, secs % 60)
}
pub fn fmt_layer(_app: &mut App) -> Option<BoxedFmtLayer> {
  Some(Box::new(fmt::layer().event_format(NyEventFormat)))
}
pub fn custom_layer(app: &mut App) -> Option<BoxedLayer> {
  fs::create_dir_all(LOG_DIR).expect("failed to create data/log directory");
  let (file_writer, guard) = tracing_appender::non_blocking(NyDailyWriter::new());
  app.insert_resource(LogGuard { _guard: guard });
  let layer = fmt::layer().with_ansi(false).event_format(NyEventFormat).with_writer(file_writer);
  Some(Box::new(layer))
}
