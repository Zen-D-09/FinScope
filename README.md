# FinScope

**Does machine learning improve stock selection in China's new-energy sector?**

FinScope is a macOS research app for comparing a four-factor stock ranking with a rolling ridge regression. It tracks 24 Chinese A-share companies across batteries, solar, wind and related supply chains. A separate financial screen lets the analyst test how excluding flagged companies affects portfolio performance.

![FinScope macOS dashboard showing the equity curve, strategy settings and four comparison runs](dashboard.png)

## What the experiment found

Over 36 months from December 2023 through November 2026, blending ridge regression with the original factors reduced the cumulative loss by **12.34 percentage points** before screening. The equal-weight portfolio of all 24 companies still outperformed every selection strategy below.

| Portfolio | Financial screen | Cumulative return | Maximum drawdown |
| --- | --- | ---: | ---: |
| All 24 stocks, equal weight | Off | +6.89% | −36.77% |
| Top 8, equal factor weights | Off | −14.65% | −41.28% |
| Top 8, equal factor weights | On | −14.65% | −41.28% |
| Top 8, 65% ridge blend | Off | −2.30% | −35.74% |
| Top 8, 65% ridge blend | On | −5.48% | −36.58% |

The screen lowered the blended portfolio's return by 3.18 percentage points. That result raises a useful question for a research team. When does a financial warning warrant investigation, and when should it automatically exclude a company?

## Research design

1. **Data timing.** Match each month-end to the latest annual report with an earlier announcement date. Calculate six-month momentum through the previous month-end.
2. **Factors.** Rank weighted ROE, low leverage, price momentum and operating cash flow relative to revenue across the universe. The dashboard shows each factor's contribution to a company's score.
3. **Learning.** Fit a ridge model on a rolling 24-month window of next-month returns relative to the universe mean. Leave a one-month gap. Normalize coefficients by their absolute sum and blend with equal factor weights. The default ridge penalty is 20.
4. **Screening.** Flag leverage of at least 70%, negative operating cash flow relative to sales and negative ROE. The optional screen excludes firms triggering at least two rules. These are research thresholds, not credit ratings.
5. **Execution.** Rebalance monthly at the close. Apply 10 basis points per side to traded value, including initial purchases, for the selected portfolio and the benchmark. Measure drawdown at month-end. Break score ties at nine decimal places by ascending ticker.

## Run locally

Use Python 3.11 or later, curl and a network connection for initial data collection. The UI is in Chinese. The generated dashboard runs offline.

```bash
python3 -m venv .venv
source .venv/bin/activate
python3 -m pip install -r requirements.txt
python3 fetch.py
python3 prepare.py
python3 build.py
```

Open `index.html`. Choose **风险预警** to inspect financial flags or **选股回测** to adjust the strategy. Click **运行回测** to rerun and **导出 CSV** to export the selected rows, monthly holdings and experiment results.

### macOS app and numerical checks

On Apple Silicon with the Xcode command-line tools installed, run these commands from the repository root after preparing the data.

```bash
bash pack.sh
./FinScope.app/Contents/MacOS/FinScope --verify
python3 verify.py
open FinScope.app
```

The Swift host embeds the dashboard in WebKit. Verification writes `verify.csv` and `mac.png`. A separate NumPy implementation checks the default portfolio's monthly net asset values and the four strategies' returns and drawdowns against the app export.

## Data and limitations

[Eastmoney](https://emweb.securities.eastmoney.com/) supplies annual indicators and announcement dates. [Tencent Securities](https://stock.qq.com/) supplies adjusted monthly prices. The ticker list and data requests are in [fetch.py](fetch.py). This release uses a fixed historical window ending in November 2026. Data availability and vendor revisions may affect later runs. The repository excludes downloaded market data, generated panels and binaries.

The hand-selected universe is subject to selection and survivorship bias. Announcement dates do not undo subsequent restatements. Monthly prices cannot fully model suspensions, price limits or market impact. These exploratory results do not establish persistent excess returns.

## Source map

| File | Role |
| --- | --- |
| [prepare.py](prepare.py) | Align disclosures, build factors and compute forward returns |
| [dashboard.html](dashboard.html) | Portfolio engine, scoring, interactive charts and CSV export |
| [build.py](build.py) | Embed the local dataset into a standalone dashboard |
| [main.swift](main.swift) | macOS window, keyboard shortcuts, export and verification |
| [verify.py](verify.py) | Independent numerical cross-check |

Developed with AI-assisted coding. The predictive model is ridge regression. Financial warnings use explicit accounting rules.
