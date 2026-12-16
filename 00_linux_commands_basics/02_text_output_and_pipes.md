# 00.2 · Console Output, Paging, Text Filtering & Pipes

Complete **Syntax**, **When to Use**, and **How to Use (with real output)** for viewing files, paging large outputs, piping streams (`|`), and filtering/transforming text.

---

## 1. Console Display, Paging & Chaining (`cat`, `more`, `less`, `clear`, `echo`, `tee`, `&&`)

| Command | Syntax | What It Does | When to Use |
|---|---|---|---|
| **`cat`** | `cat <file>` | Print entire file to `stdout` | View short config files (`<100` lines) or concatenate small files. |
| **`more`** | `more [opts] <file>` | Page output forward (`Enter` = 1 line, `Space` = page, `q` = quit) | Quick forward-only paging in minimal shells (`top \| more`). |
| **`less`** | `less [-N] <file>` | Interactive pager (up/down arrows, `/` search, `-N` line numbers, `q` quit) | Inspect multi-GB logs without loading the whole file into RAM! |
| **`clear`** | `clear` | Clear terminal scroll view | Reset noisy terminal before screenshots or fresh debug sessions (`Ctrl+L`). |
| **`echo`** | `echo "<text>"` | Print string/`$VAR` to `stdout` or file (`>` / `>>`) | Print shell variables, debug scripts, or write quick lines to files. |
| **`tee`** | `cmd \| tee [-a] <file>` | Split output simultaneously to **screen AND file** | Save build/deploy logs while still watching live progress (`-a` appends). |
| **`&&`** | `cmd1 && cmd2` | Run `cmd2` **only if `cmd1` succeeds** (exit code `0`) | Chain dependent steps safely (`cd /etc && ls` won't list wrong dir if `cd` fails!). |

### How to Use

```bash
# cat: print RHEL/OS release info
$ cat /etc/system-release
Red Hat Enterprise Linux release 8.5 (Ootpa)

# echo: print to console or write to file
$ echo "Hello World"
Hello World
$ echo "Hello World" > data.txt

# more: show first 4 lines of /etc/passwd or pipe ls output
$ more -4 /etc/passwd
root:x:0:0:root:/root:/bin/bash
bin:x:1:1:bin:/bin:/sbin/nologin
--More--(5%)

$ ls /etc | more -4

# less -N: view ~/.bashrc with line numbers
$ less -N ~/.bashrc
 1 # .bashrc
 3 if [ -f /etc/bashrc ]; then

# tee: watch test run live AND persist log
$ pytest -v | tee test_run.log

# &&: chain conditionally
$ cd /etc && ls
```

---

## 2. Extracting, Searching & Comparing Text (`grep`, `head`, `tail`, `cut`, `sort`, `diff`)

| Command | Syntax | What It Does | When to Use |
|---|---|---|---|
| **`grep`** | `grep [opts] <pat> <target>` | Search matching text/regex lines | Find `ERROR`/`500` inside logs (`-r` recursive, `-n` line#, `-i` case-insensitive). |
| **`head`** | `head -n <N> <file>` | Show first `N` lines (default `10`) | Check CSV headers & schema without opening gigabyte files. |
| **`tail`** | `tail -n <N> [-f] <file>` | Show last `N` lines (`-f` streams live) | Read newest crash tracebacks or watch live logs (`tail -f app.log`). |
| **`cut`** | `cut -d'<delim>' -f<cols>` | Slice columns by delimiter/byte | Quickly extract column 1 and 3 from clean CSV/TSV streams. |
| **`sort`** | `sort [opts] <file>` | Sort lines alphabetically or numerically (`-n`, `-r` reverse, `-u` unique) | Prepare data for `uniq -c` or rank top resource consumers (`sort -nr`). |
| **`diff`** | `diff [-u] <f1> <f2>` | Compare two files line by line | Verify config changes before deploying (`-u` unified `+`/`-` diff). |

### How to Use

```bash
# grep: find all ERROR lines recursively with filenames & line numbers
$ grep -rnE "ERROR|500" /var/log/app/

# head & tail: check CSV headers, or follow live log additions
$ head -n 5 users.csv
$ tail -n 50 -f /var/log/app.log

# cut + sort + uniq: count unique status codes in CSV column 3
$ cut -d',' -f3 orders.csv | sort | uniq -c | sort -nr
 142 completed
  19 failed

# diff: compare old vs new nginx config cleanly
$ diff -u nginx.conf.bak nginx.conf
```

---

## 3. Stream Transformation & Column Math (`sed`, `awk`)

| Command | Syntax | What It Does | When to Use |
|---|---|---|---|
| **`sed`** | `sed [opts] 's/old/new/g' <file>` | Stream text substitution/deletion | Clean or redact config files/logs in scripts (`-i.bak` edits in place w/ backup). |
| **`awk`** | `awk -F'<sep>' '{...}' <file>` | Pattern-scan columns (`$1, $2...`) & compute totals/reports | Sum CSV revenue, count HTTP endpoints, reformat logs cleanly. |

### How to Use

```bash
# sed: upgrade http:// links to https:// safely with backup
$ sed -i.bak 's|http://|https://|g' endpoints.txt

# sed: print only lines 10 to 25
$ sed -n '10,25p' app.log

# awk: sum column 3 on lines where status ($2) == "OK"
$ awk -F',' '$2 == "OK" {sum += $3} END {print "Total OK Revenue:", sum}' sales.csv
Total OK Revenue: 4250

# awk: count errors per API endpoint from access log
$ grep " 500 " access.log | awk '{cnt[$3]++} END {for (k in cnt) print cnt[k], k}'
14 /api/pay
 3 /api/checkout
```
