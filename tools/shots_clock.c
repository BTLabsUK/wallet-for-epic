// SPDX-License-Identifier: Apache-2.0
// The screen catalogue's fixed clock (tools/screens.sh): preloaded into the tour processes so two
// renders of the same source show the same dates and times.
//
// Inside flutter_tester only (every other process, the flutter tool among them, keeps the real
// clock), the wall clock starts at SHOTS_CLOCK (seconds since the epoch, UTC) when the process
// starts and runs 1000 times slower than real time: a whole tour moves it by about a second, and
// it still never stands still or goes back (timestamps used as ids stay unique). The monotonic
// clock is left alone, so timers, Stopwatch and test timeouts run at real speed.
//
//   cc -O2 -shared -fPIC -o shots_clock.so tools/shots_clock.c -ldl
//   LD_PRELOAD=shots_clock.so SHOTS_CLOCK=1795176000 flutter test ...
#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdatomic.h>
#include <stdlib.h>
#include <string.h>
#include <sys/time.h>
#include <time.h>
#include <unistd.h>

#define SLOW 1000

typedef int (*clock_gettime_fn)(clockid_t, struct timespec *);

static clock_gettime_fn real_clock_gettime;
static int faking;                 // 1 in flutter_tester with SHOTS_CLOCK set
static long long base_us;          // SHOTS_CLOCK in microseconds
static long long mono_start_ns;    // the monotonic clock when the process started
static _Atomic long long last_us;  // the last value handed out, to keep it rising

static long long mono_ns(void) {
  struct timespec ts;
  real_clock_gettime(CLOCK_MONOTONIC, &ts);
  return (long long)ts.tv_sec * 1000000000LL + ts.tv_nsec;
}

__attribute__((constructor)) static void shots_clock_init(void) {
  real_clock_gettime = (clock_gettime_fn)dlsym(RTLD_NEXT, "clock_gettime");
  const char *at = getenv("SHOTS_CLOCK");
  if (!real_clock_gettime || !at || !*at) return;
  char exe[4096];
  ssize_t n = readlink("/proc/self/exe", exe, sizeof exe - 1);
  if (n <= 0) return;
  exe[n] = 0;
  const char *name = strrchr(exe, '/');
  if (strcmp(name ? name + 1 : exe, "flutter_tester") != 0) return;
  base_us = atoll(at) * 1000000LL;
  mono_start_ns = mono_ns();
  atomic_store(&last_us, base_us);
  faking = 1;
}

static long long fake_us(void) {
  long long want = base_us + (mono_ns() - mono_start_ns) / 1000 / SLOW;
  long long prev = atomic_load(&last_us);
  for (;;) {
    long long next = want > prev ? want : prev + 1;
    if (atomic_compare_exchange_weak(&last_us, &prev, next)) return next;
  }
}

static int is_wall(clockid_t id) {
  return id == CLOCK_REALTIME || id == CLOCK_REALTIME_COARSE || id == CLOCK_TAI
      || id == CLOCK_REALTIME_ALARM;
}

int clock_gettime(clockid_t id, struct timespec *ts) {
  if (!real_clock_gettime) real_clock_gettime = (clock_gettime_fn)dlsym(RTLD_NEXT, "clock_gettime");
  if (!faking || !is_wall(id)) return real_clock_gettime(id, ts);
  long long us = fake_us();
  ts->tv_sec = us / 1000000;
  ts->tv_nsec = (us % 1000000) * 1000;
  return 0;
}

int gettimeofday(struct timeval *restrict tv, void *restrict tz) {
  if (!real_clock_gettime) real_clock_gettime = (clock_gettime_fn)dlsym(RTLD_NEXT, "clock_gettime");
  if (!faking) {
    struct timespec ts;
    int rc = real_clock_gettime(CLOCK_REALTIME, &ts);
    if (rc == 0) { tv->tv_sec = ts.tv_sec; tv->tv_usec = ts.tv_nsec / 1000; }
    if (tz) memset(tz, 0, sizeof(struct timezone));
    return rc;
  }
  long long us = fake_us();
  tv->tv_sec = us / 1000000;
  tv->tv_usec = us % 1000000;
  if (tz) memset(tz, 0, sizeof(struct timezone));
  return 0;
}

time_t time(time_t *out) {
  struct timespec ts;
  clock_gettime(CLOCK_REALTIME, &ts);
  if (out) *out = ts.tv_sec;
  return ts.tv_sec;
}
