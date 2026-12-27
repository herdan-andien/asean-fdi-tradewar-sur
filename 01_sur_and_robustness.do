********************************************************************************
* Project: Rewiring Global Supply Chains & FDI Diversion (2014-2024)
* Author:  Herdan Andien
* Data:    World Bank, World Development Indicators (WDI)
********************************************************************************

version 17
clear all
set more off

* 0. Pastikan folder output tersedia & mulai rekam hasil ke file log
capture mkdir "output"
capture log close
log using "output/sur_results.log", text replace

* 1. Load data CSV & set time-series
import delimited "data/fdi_panel_wide.csv", clear varnames(1)
tsset year

* Cek cepat ringkasan data (pastikan 11 obs per variabel, tidak ada missing)
summarize fdi_* trade_* gdpg_*

* 2. Buat variabel dummy guncangan
gen dummy_tw    = (year >= 2018)            // 2018-2024: era tarif AS-Tiongkok
gen dummy_covid = inlist(year, 2020, 2021)  // 2020-2021: puncak pandemi

* 3. Figure 1: Tren FDI Aktual 6 Negara (2014-2024)
twoway (line fdi_us year, lwidth(medthick) lcolor(navy)), ///
    title("United States") ytitle("% of GDP") xtitle("") xlabel(2014(2)2024) ///
    xline(2018, lpattern(dash) lcolor(cranberry)) graphregion(color(white)) name(g_us, replace) nodraw

twoway (line fdi_chn year, lwidth(medthick) lcolor(navy)), ///
    title("China") ytitle("% of GDP") xtitle("") xlabel(2014(2)2024) ///
    xline(2018, lpattern(dash) lcolor(cranberry)) graphregion(color(white)) name(g_chn, replace) nodraw

twoway (line fdi_idn year, lwidth(medthick) lcolor(navy)), ///
    title("Indonesia") ytitle("% of GDP") xtitle("") xlabel(2014(2)2024) ///
    xline(2018, lpattern(dash) lcolor(cranberry)) graphregion(color(white)) name(g_idn, replace) nodraw

twoway (line fdi_mys year, lwidth(medthick) lcolor(navy)), ///
    title("Malaysia") ytitle("% of GDP") xtitle("") xlabel(2014(2)2024) ///
    xline(2018, lpattern(dash) lcolor(cranberry)) graphregion(color(white)) name(g_mys, replace) nodraw

twoway (line fdi_viet year, lwidth(medthick) lcolor(navy)), ///
    title("Vietnam") ytitle("% of GDP") xtitle("") xlabel(2014(2)2024) ///
    xline(2018, lpattern(dash) lcolor(cranberry)) graphregion(color(white)) name(g_viet, replace) nodraw

twoway (line fdi_mex year, lwidth(medthick) lcolor(navy)), ///
    title("Mexico") ytitle("% of GDP") xtitle("") xlabel(2014(2)2024) ///
    xline(2018, lpattern(dash) lcolor(cranberry)) graphregion(color(white)) name(g_mex, replace) nodraw

graph combine g_us g_chn g_idn g_mys g_viet g_mex, cols(2) ///
    title("Net FDI Inflows (% of GDP), 2014-2024") ///
    note("Source: World Bank WDI. Dashed line marks 2018 tariff escalation.") ///
    graphregion(color(white))
graph export "output/fig1_fdi_trends.png", replace width(1800)

* 4. Model 1: Baseline SUR (tanpa dummy COVID) + uji Breusch-Pagan korelasi residu
di _n "=== MODEL 1: BASELINE SUR (NO COVID DUMMY) ==="
sureg (fdi_us   dummy_tw trade_us   gdpg_us)   ///
      (fdi_chn  dummy_tw trade_chn  gdpg_chn)  ///
      (fdi_idn  dummy_tw trade_idn  gdpg_idn)  ///
      (fdi_mys  dummy_tw trade_mys  gdpg_mys)  ///
      (fdi_viet dummy_tw trade_viet gdpg_viet) ///
      (fdi_mex  dummy_tw trade_mex  gdpg_mex), corr

foreach c in us chn idn mys viet mex {
    predict res_base_`c', equation(fdi_`c') residuals
}

* 5. Model 2: Full SUR (dengan dummy COVID) + uji Breusch-Pagan
di _n "=== MODEL 2: FULL SUR (+COVID DUMMY) ==="
sureg (fdi_us   dummy_tw dummy_covid trade_us   gdpg_us)   ///
      (fdi_chn  dummy_tw dummy_covid trade_chn  gdpg_chn)  ///
      (fdi_idn  dummy_tw dummy_covid trade_idn  gdpg_idn)  ///
      (fdi_mys  dummy_tw dummy_covid trade_mys  gdpg_mys)  ///
      (fdi_viet dummy_tw dummy_covid trade_viet gdpg_viet) ///
      (fdi_mex  dummy_tw dummy_covid trade_mex  gdpg_mex), corr

foreach c in us chn idn mys viet mex {
    predict res_full_`c', equation(fdi_`c') residuals
}

* 6. Figure 2: Perbandingan residu Baseline vs Full SUR (Malaysia & China)
twoway (line res_base_mys year, lpattern(dash) lcolor(gs8)) ///
       (line res_full_mys year, lwidth(medthick) lcolor(navy)), ///
       title("Malaysia (FDI_MYS)") ytitle("Residual") xtitle("") xlabel(2014(2)2024) ///
       yline(0, lcolor(cranberry) lpattern(dot)) ///
       legend(order(1 "Baseline (no COVID)" 2 "Full SUR (+COVID)") rows(1) size(small)) ///
       graphregion(color(white)) name(r_mys, replace) nodraw

twoway (line res_base_chn year, lpattern(dash) lcolor(gs8)) ///
       (line res_full_chn year, lwidth(medthick) lcolor(navy)), ///
       title("China (FDI_CHN)") ytitle("Residual") xtitle("") xlabel(2014(2)2024) ///
       yline(0, lcolor(cranberry) lpattern(dot)) ///
       legend(order(1 "Baseline (no COVID)" 2 "Full SUR (+COVID)") rows(1) size(small)) ///
       graphregion(color(white)) name(r_chn, replace) nodraw

graph combine r_mys r_chn, cols(2) ///
    title("SUR Residuals: Baseline vs. COVID-Controlled Model") ///
    graphregion(color(white))
graph export "output/fig2_residuals_compare.png", replace width(1800)

* 7. Robustness Check per negara: uji autokorelasi (DW & BG) + OLS Robust SE
di _n "=== ROBUSTNESS CHECK: OLS & AUTOCORRELATION DIAGNOSTICS ==="
foreach c in us chn idn mys viet mex {
    di _n "--- Country: `c' ---"
    quietly reg fdi_`c' dummy_tw dummy_covid trade_`c' gdpg_`c'
    estat dwatson
    estat bgodfrey, lags(1)
    reg fdi_`c' dummy_tw dummy_covid trade_`c' gdpg_`c', vce(robust)
}

log close
di _n "SELESAI! Cek folder output/."
