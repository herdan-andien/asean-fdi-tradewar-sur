# asean-fdi-tradewar-sur
SUR &amp; robust OLS replication package (Stata 17) evaluating FDI diversion across 6 economies during the US-China trade war and COVID-19 (2014-2024).
# Rewiring Global Supply Chains: FDI Diversion Across Six Economies (2014–2024)

Applied econometric replication and robustness analysis evaluating Foreign Direct Investment (FDI) shifts during the post-2018 US–China tariff escalation and the 2020–2021 COVID-19 shock across **the United States, China, Indonesia, Malaysia, Vietnam, and Mexico**.

> **Status:** Complete replication package (`Stata 17`) | **Policy Brief:** [`output/policy_brief_fdi_asean.pdf`](output/policy_brief_fdi_asean.pdf)

---

## Key Findings (SUR vs. OLS Robust Stress Test)

1. **North American Drag (US Robust, Mexico Attenuated):** The 2018–2024 tariff-era dummy (`dummy_tw`) is negative and statistically significant for the **United States** under both SUR (`-1.24 pp`, *p* < 0.001) and OLS with robust standard errors (`-1.20 pp`, *p* = 0.023). **Mexico** shows a negative shift under SUR (`-0.80 pp`, *p* < 0.001) that attenuates to the 10% level under robust OLS (`-0.87 pp`, *p* = 0.066).
2. **China's Delayed Decoupling:** China's tariff-era dummy is insignificant, while its 2020–2021 pandemic dummy is *positive* and robust across both estimators (SUR: `+1.11 pp`, *p* = 0.002; OLS robust: `+1.04 pp`, *p* = 0.046). Net FDI inflows fell steeply only *after* 2021—from `1.89%` of GDP (2021) to `0.10%` (2024).
3. **Malaysia's Pandemic-Era Surge (Most Robust ASEAN Signal):** None of the three ASEAN economies exhibit a statistically significant positive tariff-era dummy. Malaysia records a sharp, robust pandemic-era jump (SUR: `+3.39 pp`, *p* < 0.001; OLS robust: `+3.26 pp`, *p* = 0.008), peaking at `5.42%` of GDP in 2021, alongside a positive real GDP growth link (`+0.49 pp`, *p* = 0.021).
4. **Why Robustness Checks Matter:** The Breusch–Pagan test of cross-equation independence fails to reject independence (`chi2(15) = 20.44, p = 0.156`). Consequently, headline SUR coefficients that lose significance under robust OLS—such as Malaysia's negative trade-openness coefficient (`-0.09 pp` SUR vs. `-0.04 pp, p = 0.526` OLS) and Indonesia's trade-openness coefficient (`+0.11 pp` SUR vs. `+0.11 pp, p = 0.238` OLS)—are **not** treated as reliable policy findings.

---

## Repository Structure

```text
asean-fdi-tradewar-sur/
├── README.md
├── data/
│   └── fdi_panel_wide.csv           # Balanced panel (2014–2024), World Bank WDI (decimal dot)
├── code/
│   └── 01_sur_and_robustness.do     # Stata 17 replication, charts, SUR, OLS robust, DW/BG tests
└── output/
    ├── sur_results.log              # Full estimation and diagnostic log
    ├── fig1_fdi_trends.png          # Net FDI inflows (% of GDP), 6 economies
    ├── fig2_residuals_compare.png   # Baseline vs. +COVID SUR residuals (Malaysia & China)
    └── policy_brief_fdi_asean.pdf   # 2-page policy brief
```

---

## Data & Methodology

* **Source:** World Bank, World Development Indicators (WDI), annual observations 2014–2024 (*T* = 11 years × 6 countries = 66 system observations).
* **Variables:** Net FDI inflows (`% of GDP`, dependent variable); `dummy_tw` (`= 1` for 2018–2024); `dummy_covid` (`= 1` for 2020–2021); trade openness (`% of GDP`); real GDP growth (`%`). (`gfcf_*` and `inf_*` are retained in the CSV for sensitivity checks.)
* **Estimators:**
  1. Six-equation Seemingly Unrelated Regression (`sureg, corr`) — baseline and COVID-controlled specifications.
  2. Equation-by-equation OLS with heteroskedasticity-robust SE (`reg, vce(robust)`), Durbin–Watson, and Breusch–Godfrey LM(`1`) checks.
* **Key Limitations:** Small time dimension (*T* = 11; 6 degrees of freedom per equation), low power of serial correlation tests (low DW in China `1.15` and Vietnam `1.09`), absence of sectoral/bilateral FDI data, and potential confounding in `dummy_tw` (2018–2024) from post-2021 global monetary tightening. Coefficients reflect conditional macro-period associations, not strict causal tariff elasticities.

---

## How to Reproduce

1. Open Stata (version 17 or newer).
2. Set working directory to the repository root: `cd "path/to/asean-fdi-tradewar-sur"`.
3. Run `do "code/01_sur_and_robustness.do"`.
4. All figures and `sur_results.log` will regenerate inside `output/`.

---

## Origin & Attribution

Adapted and independently extended in Stata (adding full robustness checks, Breusch–Pagan/Breusch–Godfrey diagnostics, corrected visualizations, and a policy synthesis) from an original Master's coursework study at Universiti Kebangsaan Malaysia (UKM).

**Author:** Herdan Andien | [www.linkedin.com/in/herdan-andien] | [danzinadjin@gmail.com]
