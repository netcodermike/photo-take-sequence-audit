#!/usr/bin/env bash
set -euo pipefail
if [[ $# -ne 1 || ! -r $1 || ! -f $1 ]]; then
  printf '%s\n' 'Usage: bash app.sh session.tsv' >&2
  exit 2
fi

LC_ALL=C awk -F '\t' '
  function reject(message) {
    printf "Row %d: %s\n", NR, message > "/dev/stderr"
    bad = 1
    exit 2
  }
  function range(start, finish, result) {
    result = start
    if (finish > start) result = start "-" finish
    return result
  }
  { sub(/\r$/, "") }
  NR == 1 {
    if ($0 != "series\ttake") reject("expected the series and take columns")
    next
  }
  {
    if (NF != 2 || $1 !~ /^[A-Za-z][A-Za-z0-9_-]*$/ || length($1) > 30 ||
        $2 !~ /^[0-9]+$/ || length($2) > 5 || $2+0 < 1) reject("invalid series or take number")
    s = $1
    n = $2+0
    if (!(s in first_num)) {
      order[++series_count] = s
      first_num[s] = last_num[s] = n
    }
    if (n < first_num[s]) first_num[s] = n
    if (n > last_num[s]) last_num[s] = n
    if ((s in previous) && n < previous[s]) {
      backward[s] = backward[s] (backward[s] == "" ? "" : ",") NR
    }
    previous[s] = n
    found[s,n]++
  }
  END {
    if (bad) exit 2
    if (!NR) reject("missing TSV header")
    print "series\tstart\tend\tmissing_ranges\tduplicate_takes\tbackward_rows"
    for (idx = 1; idx <= series_count; idx++) {
      s = order[idx]
      missing = duplicates = ""
      n = first_num[s]
      while (n <= last_num[s]) {
        if (!((s SUBSEP n) in found)) {
          start = n
          while (n < last_num[s] && !((s SUBSEP (n+1)) in found)) n++
          missing = missing (missing == "" ? "" : ",") range(start, n)
        } else if (found[s,n] > 1) {
          duplicates = duplicates (duplicates == "" ? "" : ",") n
        }
        n++
      }
      printf "%s\t%d\t%d\t%s\t%s\t%s\n", s, first_num[s], last_num[s],
        missing == "" ? "-" : missing, duplicates == "" ? "-" : duplicates,
        backward[s] == "" ? "-" : backward[s]
    }
  }
' < "$1"
