# Photo Take Sequence Audit

Use Bash and AWK to find missing, repeated, and out-of-order photograph numbers in a synthetic session list.

![Output from the bundled sample run](docs/demo.webp)

## Run

Use Bash and AWK on Linux or macOS, or Git Bash on Windows.

```sh
bash app.sh sample.tsv
```

Keep the tab-separated series and take columns. Number takes from 1 to 99999. Each series is audited independently from its smallest observed take to its largest. Backward rows are line numbers whose take number fell below the previous one observed in the same series. Leading and trailing gaps require a known session range, so only interior gaps are reported.

Run `python check.py` with Python 3.11 or newer to verify the sample and validation behavior.
