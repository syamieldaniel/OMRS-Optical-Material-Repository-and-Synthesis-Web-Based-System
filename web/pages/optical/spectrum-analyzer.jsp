<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, com.omrs.model.*, com.omrs.util.HtmlUtil" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Spectrum &amp; Band-Gap Analyzer - OMRS</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.4/dist/chart.umd.min.js"></script>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        body { background: #f5f1ed; color: #111827; font-size: 15px; line-height: 1.6; }

        .surface {
            background: rgba(255, 255, 255, 0.92);
            backdrop-filter: blur(20px);
            border: 1px solid rgba(167, 139, 250, 0.22);
            box-shadow: 0 8px 30px rgba(15, 23, 42, 0.06);
        }

        .hero {
            background: linear-gradient(135deg, #ffffff 0%, #faf5ff 50%, #ecfeff 100%);
            border: 1px solid rgba(124, 58, 237, 0.18);
            box-shadow: 0 10px 30px rgba(76, 29, 149, 0.07);
        }

        .btn-primary {
            background: linear-gradient(135deg, #7c3aed 0%, #6d28d9 100%);
            color: #ffffff;
            transition: all 0.2s ease;
            box-shadow: 0 6px 18px rgba(124, 58, 237, 0.24);
            font-weight: 600;
        }
        .btn-primary:hover {
            transform: translateY(-1px);
            background: linear-gradient(135deg, #6d28d9 0%, #5b21b6 100%);
            box-shadow: 0 10px 24px rgba(124, 58, 237, 0.32);
        }

        .preset-btn {
            border: 1px solid rgba(124, 58, 237, 0.20);
            background: #ffffff;
            color: #374151;
            transition: all 0.18s ease;
        }
        .preset-btn:hover {
            border-color: #7c3aed;
            background: #faf5ff;
            color: #5b21b6;
            transform: translateY(-1px);
        }
        .preset-btn.active {
            border-color: #7c3aed;
            background: linear-gradient(135deg, #7c3aed 0%, #6d28d9 100%);
            color: #ffffff;
            box-shadow: 0 6px 16px rgba(124, 58, 237, 0.24);
        }

        .dropzone {
            border: 2px dashed rgba(124, 58, 237, 0.32);
            background: rgba(250, 245, 255, 0.65);
            transition: all 0.2s ease;
        }
        .dropzone.dragover {
            border-color: #7c3aed;
            background: rgba(237, 233, 254, 0.9);
            transform: scale(1.01);
        }

        .chart-box {
            position: relative;
            height: 360px;
            width: 100%;
        }

        .range-slider {
            accent-color: #7c3aed;
        }

        .formula-pill {
            background: #0f172a;
            color: #e2e8f0;
            font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
        }
    </style>
</head>
<body class="min-h-screen">
    <%
        TestData selectedTestData = (TestData) request.getAttribute("selectedTestData");
        Experiment selectedExperiment = (Experiment) request.getAttribute("selectedExperiment");
        String loadWarning = (String) request.getAttribute("loadWarning");
        List<Map<String, String>> availableFiles = (List<Map<String, String>>) request.getAttribute("availableFiles");
        String preloadedId = selectedTestData != null ? selectedTestData.getTestDataId() : "";
        String preloadedName = selectedTestData != null ? selectedTestData.getFileName() : "";
        String preloadedType = selectedTestData != null && selectedTestData.getTestType() != null ? selectedTestData.getTestType() : "";
    %>

    <div class="flex min-h-screen">
        <%@ include file="../common/sidebar.jsp" %>

        <main class="flex-1 lg:ml-64 p-4 sm:p-6 lg:p-10 pt-20 lg:pt-10 pb-20">
            <!-- Hero Header -->
            <section class="hero rounded-2xl p-6 lg:p-8 mb-6">
                <div class="flex flex-col xl:flex-row xl:items-end justify-between gap-6">
                    <div class="max-w-3xl">
                        <div class="inline-flex items-center gap-2 rounded-full bg-white border border-purple-200 px-3 py-1 text-xs font-bold uppercase tracking-wider text-purple-700 mb-3">
                            <i class="fas fa-chart-line"></i>
                            Optical Characterization Workbench
                        </div>
                        <h1 class="text-3xl lg:text-4xl font-extrabold text-gray-900 leading-tight mb-2">
                            Spectrum Plotter &amp; Band-Gap (Tauc) Analyzer
                        </h1>
                        <p class="text-gray-600">
                            Plot UV-Vis, FTIR, or XRD data from CSV/TXT lab files, detect spectral peaks, smooth signals, and estimate optical band gap (E<sub>g</sub>) via Tauc linear extrapolation.
                        </p>
                    </div>
                    <div class="flex flex-wrap gap-2">
                        <button type="button" onclick="exportChartPng('spectrum')" class="px-4 py-2.5 rounded-xl bg-white border border-purple-200 hover:border-purple-400 text-purple-700 font-semibold text-sm inline-flex items-center gap-2 transition">
                            <i class="fas fa-image"></i> Export Spectrum PNG
                        </button>
                        <button type="button" onclick="exportChartPng('tauc')" class="px-4 py-2.5 rounded-xl bg-white border border-cyan-200 hover:border-cyan-400 text-cyan-800 font-semibold text-sm inline-flex items-center gap-2 transition">
                            <i class="fas fa-chart-area"></i> Export Tauc PNG
                        </button>
                        <button type="button" onclick="exportAnalysisCsv()" class="btn-primary px-4 py-2.5 rounded-xl text-sm inline-flex items-center gap-2">
                            <i class="fas fa-file-csv"></i> Download Report CSV
                        </button>
                    </div>
                </div>

                <% if (selectedTestData != null && selectedExperiment != null) { %>
                <div class="mt-5 pt-4 border-t border-purple-200/70 flex flex-wrap items-center justify-between gap-3 text-sm">
                    <div class="flex items-center gap-2 text-purple-900 font-semibold">
                        <i class="fas fa-link text-purple-600"></i>
                        <span>Loaded from Experiment <strong><%= HtmlUtil.esc(selectedExperiment.getExperimentId()) %></strong> — <%= HtmlUtil.esc(selectedExperiment.getTitle()) %></span>
                        <span class="px-2.5 py-0.5 rounded-full bg-purple-100 text-purple-700 text-xs font-bold"><%= HtmlUtil.esc(preloadedName) %></span>
                    </div>
                    <a href="${pageContext.request.contextPath}/download?testDataId=<%= HtmlUtil.esc(preloadedId) %>" class="text-purple-700 font-semibold hover:underline inline-flex items-center gap-1.5">
                        <i class="fas fa-download"></i> Download Raw File
                    </a>
                </div>
                <% } %>
            </section>

            <% if (loadWarning != null && !loadWarning.isEmpty()) { %>
            <div class="mb-6 rounded-2xl border border-amber-200 bg-amber-50 px-5 py-4 text-amber-800 text-sm font-semibold flex items-center gap-3">
                <i class="fas fa-triangle-exclamation text-amber-600"></i>
                <span><%= HtmlUtil.esc(loadWarning) %></span>
            </div>
            <% } %>

            <!-- Data Source Bar -->
            <section class="surface rounded-2xl p-6 mb-6">
                <div class="grid grid-cols-1 xl:grid-cols-12 gap-6 items-start">
                    <!-- Drag & Drop File Upload -->
                    <div class="xl:col-span-4">
                        <label class="block text-xs font-bold uppercase tracking-wider text-gray-600 mb-2">1. Upload CSV / TXT / DAT Lab File</label>
                        <div id="spectrumDropzone" class="dropzone rounded-xl p-5 text-center cursor-pointer" onclick="document.getElementById('spectrumFileInput').click()">
                            <input type="file" id="spectrumFileInput" accept=".csv,.txt,.dat" class="hidden">
                            <i class="fas fa-cloud-arrow-up text-purple-600 text-2xl mb-2"></i>
                            <p class="text-sm font-semibold text-gray-900">Click or drop a spectral file here</p>
                            <p class="text-xs text-gray-500 mt-1">Two-column X,Y data (comma, tab, or space separated)</p>
                        </div>
                    </div>

                    <!-- Load from OMRS Experiment File -->
                    <div class="xl:col-span-4">
                        <label class="block text-xs font-bold uppercase tracking-wider text-gray-600 mb-2">2. Load From OMRS Experiment Attachment</label>
                        <div class="space-y-2.5">
                            <select id="omrsFilePicker" class="w-full px-3.5 py-2.5 rounded-xl bg-white border border-purple-200 text-sm text-gray-900 focus:outline-none focus:border-purple-500 focus:ring-2 focus:ring-purple-200">
                                <option value="">Select an attached CSV / TXT / DAT file...</option>
                                <% if (availableFiles != null) {
                                    for (Map<String, String> item : availableFiles) {
                                        String itemId = item.get("testDataId");
                                        String label = item.get("experimentId") + " [" + item.get("testType") + "] " + item.get("fileName");
                                %>
                                <option value="<%= HtmlUtil.esc(itemId) %>"
                                        data-type="<%= HtmlUtil.esc(item.get("testType")) %>"
                                        data-name="<%= HtmlUtil.esc(item.get("fileName")) %>"
                                        <%= itemId.equals(preloadedId) ? "selected" : "" %>><%= HtmlUtil.esc(label) %></option>
                                <% } } %>
                            </select>
                            <button type="button" onclick="loadSelectedOmrsFile()" class="w-full px-4 py-2.5 rounded-xl bg-purple-50 hover:bg-purple-100 text-purple-700 border border-purple-200 text-sm font-semibold inline-flex items-center justify-center gap-2 transition">
                                <i class="fas fa-flask"></i> Load Selected Experiment Data
                            </button>
                            <p id="sourceStatusText" class="text-xs text-gray-600 font-medium"></p>
                        </div>
                    </div>

                    <!-- Built-in Optical Sample Presets -->
                    <div class="xl:col-span-4">
                        <label class="block text-xs font-bold uppercase tracking-wider text-gray-600 mb-2">3. Or Try Instant Optical Presets</label>
                        <div class="grid grid-cols-2 gap-2">
                            <button type="button" class="preset-btn rounded-xl px-3 py-2.5 text-xs font-bold text-left" data-preset="zno" onclick="loadPreset('zno')">
                                <span class="block">ZnO Thin Film</span>
                                <span class="text-[11px] font-normal opacity-80">UV-Vis • E<sub>g</sub> ≈ 3.2 eV</span>
                            </button>
                            <button type="button" class="preset-btn rounded-xl px-3 py-2.5 text-xs font-bold text-left" data-preset="tio2" onclick="loadPreset('tio2')">
                                <span class="block">TiO<sub>2</sub> Anatase</span>
                                <span class="text-[11px] font-normal opacity-80">UV-Vis • Indirect</span>
                            </button>
                            <button type="button" class="preset-btn rounded-xl px-3 py-2.5 text-xs font-bold text-left" data-preset="ftir" onclick="loadPreset('ftir')">
                                <span class="block">PMMA–Silica</span>
                                <span class="text-[11px] font-normal opacity-80">FTIR • 4000–500 cm⁻¹</span>
                            </button>
                            <button type="button" class="preset-btn rounded-xl px-3 py-2.5 text-xs font-bold text-left" data-preset="gold" onclick="loadPreset('gold')">
                                <span class="block">Au Nanoparticles</span>
                                <span class="text-[11px] font-normal opacity-80">UV-Vis • LSPR ~525 nm</span>
                            </button>
                        </div>
                    </div>
                </div>

                <!-- Expandable Raw Data Editor -->
                <div class="mt-4 pt-4 border-t border-purple-100">
                    <button type="button" onclick="toggleRawEditor()" class="text-xs font-bold text-purple-700 hover:underline inline-flex items-center gap-1.5">
                        <i class="fas fa-table"></i>
                        <span id="rawEditorToggleText">Paste or Edit Raw XY Data</span>
                    </button>
                    <div id="rawEditorBox" class="hidden mt-3 space-y-2">
                        <textarea id="rawDataTextarea" rows="5" class="w-full rounded-xl border border-purple-200 p-3 text-xs font-mono bg-white focus:outline-none focus:border-purple-500" placeholder="wavelength_nm,absorbance&#10;300,1.25&#10;330,1.21"></textarea>
                        <div class="flex justify-end">
                            <button type="button" onclick="parseAndPlotRawText('Custom Pasted Data')" class="btn-primary px-4 py-2 rounded-lg text-xs">
                                <i class="fas fa-play mr-1.5"></i>Plot Data
                            </button>
                        </div>
                    </div>
                </div>
            </section>

            <!-- KPI Summary Row -->
            <section class="grid grid-cols-2 lg:grid-cols-4 gap-4 mb-6">
                <div class="surface rounded-2xl p-5">
                    <p class="text-xs font-bold uppercase tracking-wider text-gray-500">Data Points</p>
                    <p id="kpiPoints" class="text-2xl font-extrabold text-gray-900 mt-1">—</p>
                    <p id="kpiRange" class="text-xs text-gray-600 mt-1">Range: —</p>
                </div>
                <div class="surface rounded-2xl p-5">
                    <p class="text-xs font-bold uppercase tracking-wider text-gray-500">Dominant Peak</p>
                    <p id="kpiMaxPeak" class="text-2xl font-extrabold text-purple-700 mt-1">—</p>
                    <p id="kpiMaxPeakSub" class="text-xs text-gray-600 mt-1">Y max: —</p>
                </div>
                <div class="surface rounded-2xl p-5 border-cyan-200">
                    <p class="text-xs font-bold uppercase tracking-wider text-cyan-700">Estimated Band Gap (E<sub>g</sub>)</p>
                    <p id="kpiBandGap" class="text-2xl font-extrabold text-cyan-800 mt-1">—</p>
                    <p id="kpiEdgeNm" class="text-xs text-gray-600 mt-1">Absorption edge: —</p>
                </div>
                <div class="surface rounded-2xl p-5">
                    <p class="text-xs font-bold uppercase tracking-wider text-gray-500">Tauc Linear Fit (R²)</p>
                    <p id="kpiR2" class="text-2xl font-extrabold text-green-700 mt-1">—</p>
                    <p id="kpiFitWindow" class="text-xs text-gray-600 mt-1">Fit window: —</p>
                </div>
            </section>

            <!-- Charts Grid -->
            <div class="grid grid-cols-1 xl:grid-cols-12 gap-6 mb-6">
                <!-- Primary Spectrum Plot -->
                <section class="surface rounded-2xl p-6 xl:col-span-7">
                    <div class="flex flex-wrap items-center justify-between gap-3 mb-4">
                        <div>
                            <h2 id="spectrumChartTitle" class="text-lg font-bold text-gray-900">Optical Spectrum</h2>
                            <p id="spectrumChartSubtitle" class="text-xs text-gray-500">Interactive hover inspection with automatic peak detection</p>
                        </div>
                        <div class="flex flex-wrap items-center gap-2 text-xs">
                            <select id="spectrumModeSelect" onchange="recomputeAll()" class="px-2.5 py-1.5 rounded-lg border border-purple-200 bg-white font-semibold text-gray-800">
                                <option value="uvvis_abs">UV-Vis Absorbance (nm)</option>
                                <option value="uvvis_trans">UV-Vis % Transmittance (nm)</option>
                                <option value="ftir_trans">FTIR % Transmittance (cm⁻¹)</option>
                                <option value="xrd">XRD / General XY</option>
                            </select>
                            <select id="smoothingSelect" onchange="recomputeAll()" class="px-2.5 py-1.5 rounded-lg border border-purple-200 bg-white font-semibold text-gray-800" title="Moving average smoothing">
                                <option value="1">Raw (No Smooth)</option>
                                <option value="3">3-pt Smooth</option>
                                <option value="5">5-pt Smooth</option>
                                <option value="7">7-pt Smooth</option>
                            </select>
                        </div>
                    </div>

                    <div class="flex flex-wrap items-center gap-4 mb-4 text-xs font-semibold text-gray-700">
                        <label class="inline-flex items-center gap-1.5 cursor-pointer">
                            <input type="checkbox" id="normalizeToggle" onchange="recomputeAll()" class="accent-purple-600 rounded">
                            Normalize Y (0–1)
                        </label>
                        <label class="inline-flex items-center gap-1.5 cursor-pointer">
                            <input type="checkbox" id="reverseXToggle" onchange="recomputeAll()" class="accent-purple-600 rounded">
                            Reverse X-Axis (FTIR convention)
                        </label>
                        <label class="inline-flex items-center gap-1.5 cursor-pointer">
                            <input type="checkbox" id="showPeaksToggle" checked onchange="recomputeAll()" class="accent-purple-600 rounded">
                            Highlight Peaks
                        </label>
                    </div>

                    <div class="chart-box">
                        <canvas id="spectrumCanvas"></canvas>
                    </div>
                </section>

                <!-- Tauc Band-Gap Plot -->
                <section class="surface rounded-2xl p-6 xl:col-span-5 flex flex-col">
                    <div class="flex flex-wrap items-center justify-between gap-2 mb-3">
                        <div>
                            <h2 class="text-lg font-bold text-gray-900">Tauc Band-Gap Plot</h2>
                            <p class="text-xs text-gray-500">Extrapolate linear edge to y = 0 for E<sub>g</sub> (eV)</p>
                        </div>
                        <button type="button" onclick="autoFitTauc()" class="px-3 py-1.5 rounded-lg bg-cyan-50 hover:bg-cyan-100 text-cyan-800 border border-cyan-200 text-xs font-bold transition">
                            <i class="fas fa-wand-magic-sparkles mr-1"></i>Auto-Fit
                        </button>
                    </div>

                    <div class="grid grid-cols-2 gap-3 mb-3 text-xs">
                        <div>
                            <label class="block font-bold text-gray-600 mb-1">Transition Type</label>
                            <select id="taucExponentSelect" onchange="recomputeTauc(true)" class="w-full px-2.5 py-1.5 rounded-lg border border-purple-200 bg-white font-semibold text-gray-800">
                                <option value="2">Direct Allowed (n = 2)</option>
                                <option value="0.5">Indirect Allowed (n = 0.5)</option>
                                <option value="0.6667">Direct Forbidden (n = 2/3)</option>
                                <option value="0.3333">Indirect Forbidden (n = 1/3)</option>
                            </select>
                        </div>
                        <div>
                            <label class="block font-bold text-gray-600 mb-1">Formula</label>
                            <div id="taucFormulaBox" class="formula-pill rounded-lg px-2.5 py-1.5 text-[11px] truncate">
                                (αhν)² = B(hν − E_g)
                            </div>
                        </div>
                    </div>

                    <div id="taucUnavailableNotice" class="hidden flex-1 rounded-xl border border-purple-100 bg-purple-50/60 p-6 flex flex-col items-center justify-center text-center">
                        <i class="fas fa-wave-square text-purple-500 text-2xl mb-2"></i>
                        <p class="text-sm font-bold text-gray-900">Tauc Analysis Applies to UV-Vis Spectra</p>
                        <p class="text-xs text-gray-600 mt-1 max-w-xs">
                            Switch mode to <strong>UV-Vis Absorbance</strong> or <strong>UV-Vis % Transmittance</strong> (wavelength in nm) to compute optical band gap E<sub>g</sub>.
                        </p>
                    </div>

                    <div id="taucActiveContainer" class="flex-1 flex flex-col">
                        <div class="chart-box" style="height: 255px;">
                            <canvas id="taucCanvas"></canvas>
                        </div>

                        <div class="mt-3 pt-3 border-t border-purple-100 grid grid-cols-2 gap-4 text-xs">
                            <div>
                                <div class="flex justify-between font-semibold text-gray-700 mb-1">
                                    <span>Fit Min (eV)</span>
                                    <span id="fitMinLabel" class="font-mono text-purple-700">—</span>
                                </div>
                                <input type="range" id="fitMinSlider" step="0.02" oninput="onFitSliderChange()" class="range-slider w-full">
                            </div>
                            <div>
                                <div class="flex justify-between font-semibold text-gray-700 mb-1">
                                    <span>Fit Max (eV)</span>
                                    <span id="fitMaxLabel" class="font-mono text-purple-700">—</span>
                                </div>
                                <input type="range" id="fitMaxSlider" step="0.02" oninput="onFitSliderChange()" class="range-slider w-full">
                            </div>
                        </div>
                    </div>
                </section>
            </div>

            <!-- Detected Peaks Table -->
            <section class="surface rounded-2xl p-6">
                <div class="flex flex-wrap items-center justify-between gap-2 mb-4">
                    <div>
                        <h2 class="text-lg font-bold text-gray-900">Detected Spectral Features &amp; Peaks</h2>
                        <p class="text-xs text-gray-500">Top local maxima (or absorption troughs for transmittance spectra)</p>
                    </div>
                    <span id="peakCountBadge" class="px-3 py-1 rounded-full bg-purple-100 text-purple-700 text-xs font-bold">0 peaks</span>
                </div>
                <div class="overflow-x-auto">
                    <table class="w-full text-sm">
                        <thead>
                            <tr class="border-b border-purple-100 bg-purple-50/60 text-left text-xs font-bold text-gray-700 uppercase tracking-wider">
                                <th class="px-4 py-3">#</th>
                                <th class="px-4 py-3" id="peakXHeader">X Position</th>
                                <th class="px-4 py-3" id="peakYHeader">Intensity / Value</th>
                                <th class="px-4 py-3">Photon Energy (eV)</th>
                                <th class="px-4 py-3">Spectral Region</th>
                            </tr>
                        </thead>
                        <tbody id="peaksTableBody">
                            <tr>
                                <td colspan="5" class="px-4 py-8 text-center text-gray-500">Load a dataset to detect spectral peaks.</td>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </section>
        </main>
    </div>

    <script>
        const CONTEXT_PATH = '${pageContext.request.contextPath}';
        const PRELOADED_TEST_DATA_ID = '<%= HtmlUtil.esc(preloadedId) %>';
        const PRELOADED_FILE_NAME = '<%= HtmlUtil.esc(preloadedName) %>';
        const PRELOADED_TEST_TYPE = '<%= HtmlUtil.esc(preloadedType) %>';

        const PRESETS = {
            zno: {
                name: 'ZnO Thin Film (UV-Vis Absorbance)',
                mode: 'uvvis_abs',
                exponent: '2',
                csv: [
                    'wavelength_nm,absorbance',
                    '280,1.62', '300,1.58', '320,1.52', '340,1.44', '355,1.34',
                    '365,1.21', '372,1.05', '378,0.88', '383,0.71', '388,0.54',
                    '394,0.38', '402,0.25', '415,0.16', '435,0.11', '460,0.08',
                    '500,0.06', '560,0.05', '650,0.04', '750,0.035', '850,0.03'
                ].join('\n')
            },
            tio2: {
                name: 'TiO2 Anatase Photocatalyst (UV-Vis Absorbance)',
                mode: 'uvvis_abs',
                exponent: '0.5',
                csv: [
                    'wavelength_nm,absorbance',
                    '290,1.45', '310,1.38', '330,1.26', '345,1.12', '358,0.96',
                    '368,0.80', '376,0.65', '385,0.50', '395,0.36', '405,0.24',
                    '418,0.15', '435,0.09', '460,0.06', '500,0.045', '560,0.038',
                    '640,0.032', '740,0.028', '850,0.025'
                ].join('\n')
            },
            ftir: {
                name: 'PMMA-Silica Optical Composite (FTIR Transmittance)',
                mode: 'ftir_trans',
                exponent: '2',
                csv: [
                    'wavenumber_cm1,transmittance_pct',
                    '4000,95', '3750,94', '3450,82', '3200,91', '2995,62',
                    '2950,56', '2840,78', '2600,93', '2350,88', '2000,94',
                    '1850,92', '1728,18', '1640,86', '1520,90', '1450,48',
                    '1385,68', '1270,54', '1190,34', '1148,22', '1085,26',
                    '985,62', '906,58', '840,66', '759,44', '650,82', '500,88'
                ].join('\n')
            },
            gold: {
                name: 'Gold Nanoparticles Colloid (LSPR UV-Vis)',
                mode: 'uvvis_abs',
                exponent: '2',
                csv: [
                    'wavelength_nm,absorbance',
                    '350,0.42', '380,0.38', '410,0.34', '440,0.32', '470,0.38',
                    '495,0.58', '512,0.88', '525,1.18', '538,0.96', '555,0.62',
                    '580,0.34', '610,0.18', '650,0.11', '700,0.08', '760,0.06', '820,0.05'
                ].join('\n')
            }
        };

        let rawPoints = [];
        let processedPoints = [];
        let detectedPeaks = [];
        let taucPoints = [];
        let currentDatasetName = '';
        let currentXLabel = 'X';
        let currentYLabel = 'Y';
        let lastTaucFit = null;
        let spectrumChart = null;
        let taucChart = null;

        function setStatus(msg, isError) {
            const el = document.getElementById('sourceStatusText');
            if (!el) return;
            el.textContent = msg;
            el.className = isError ? 'text-xs text-red-600 font-semibold' : 'text-xs text-purple-700 font-semibold';
        }

        function toggleRawEditor() {
            const box = document.getElementById('rawEditorBox');
            box.classList.toggle('hidden');
            document.getElementById('rawEditorToggleText').textContent =
                box.classList.contains('hidden') ? 'Paste or Edit Raw XY Data' : 'Hide Raw XY Data Editor';
        }

        function parseSpectralText(text) {
            const lines = text.split(/\r?\n/);
            const points = [];
            let headerX = '';
            let headerY = '';

            for (const rawLine of lines) {
                const line = rawLine.trim();
                if (!line || line.startsWith('#') || line.startsWith('//')) continue;

                const parts = line.includes(',')
                    ? line.split(',').map(s => s.trim())
                    : line.split(/[\t;\s]+/).map(s => s.trim());

                if (parts.length < 2) continue;

                const x = parseFloat(parts[0]);
                const y = parseFloat(parts[1]);
                if (!Number.isFinite(x) || !Number.isFinite(y)) {
                    if (!headerX && parts[0]) {
                        headerX = parts[0];
                        headerY = parts[1] || '';
                    }
                    continue;
                }
                points.push({ x, y });
            }

            points.sort((a, b) => a.x - b.x);
            return { points, headerX, headerY };
        }

        function inferSpectrumMode(headerX, headerY, testType, points) {
            const combined = (headerX + ' ' + headerY + ' ' + testType).toLowerCase();
            if (combined.includes('ftir') || combined.includes('wavenumber') || combined.includes('cm-1') || combined.includes('cm1')) {
                return 'ftir_trans';
            }
            if (combined.includes('xrd') || combined.includes('2theta') || combined.includes('theta')) {
                return 'xrd';
            }
            if (combined.includes('transmittance') || combined.includes('%t')) {
                return 'uvvis_trans';
            }
            if (points.length > 0) {
                const maxX = points[points.length - 1].x;
                const maxY = Math.max(...points.map(p => p.y));
                if (maxX > 1500) return 'ftir_trans';
                if (maxX >= 180 && maxX <= 1400) {
                    return maxY > 5 ? 'uvvis_trans' : 'uvvis_abs';
                }
            }
            return 'uvvis_abs';
        }

        function loadPreset(key) {
            const preset = PRESETS[key];
            if (!preset) return;
            document.querySelectorAll('.preset-btn').forEach(btn => {
                btn.classList.toggle('active', btn.getAttribute('data-preset') === key);
            });
            document.getElementById('rawDataTextarea').value = preset.csv;
            document.getElementById('spectrumModeSelect').value = preset.mode;
            document.getElementById('taucExponentSelect').value = preset.exponent;
            document.getElementById('reverseXToggle').checked = (preset.mode === 'ftir_trans');
            parseAndPlotRawText(preset.name, true);
        }

        async function loadOmrsFileById(testDataId, fileName, testType) {
            if (!testDataId) return;
            setStatus('Loading ' + (fileName || testDataId) + '...', false);
            document.querySelectorAll('.preset-btn').forEach(btn => btn.classList.remove('active'));
            try {
                const res = await fetch(CONTEXT_PATH + '/download?testDataId=' + encodeURIComponent(testDataId) + '&action=view');
                if (!res.ok) {
                    throw new Error('File unavailable on server (HTTP ' + res.status + '). Try another file or preset.');
                }
                const text = await res.text();
                document.getElementById('rawDataTextarea').value = text;
                const parsed = parseSpectralText(text);
                if (parsed.points.length < 2) {
                    throw new Error('This file does not contain plottable numeric X,Y columns.');
                }
                const guessedMode = inferSpectrumMode(parsed.headerX, parsed.headerY, testType || '', parsed.points);
                document.getElementById('spectrumModeSelect').value = guessedMode;
                document.getElementById('reverseXToggle').checked = (guessedMode === 'ftir_trans');
                parseAndPlotRawText(fileName || testDataId, true);
                setStatus('Loaded ' + (fileName || testDataId) + ' (' + parsed.points.length + ' points)', false);
            } catch (err) {
                setStatus(err.message, true);
            }
        }

        function loadSelectedOmrsFile() {
            const picker = document.getElementById('omrsFilePicker');
            const opt = picker.options[picker.selectedIndex];
            if (!picker.value) {
                setStatus('Select an attached file from the list first.', true);
                return;
            }
            loadOmrsFileById(picker.value, opt.getAttribute('data-name'), opt.getAttribute('data-type'));
        }

        function parseAndPlotRawText(name, preserveMode) {
            const text = document.getElementById('rawDataTextarea').value || '';
            const parsed = parseSpectralText(text);
            if (parsed.points.length < 2) {
                setStatus('Need at least 2 valid numeric X,Y rows to plot.', true);
                return;
            }
            rawPoints = parsed.points;
            currentDatasetName = name || 'Spectrum';
            currentXLabel = parsed.headerX || 'X';
            currentYLabel = parsed.headerY || 'Y';

            if (!preserveMode) {
                const guessedMode = inferSpectrumMode(parsed.headerX, parsed.headerY, '', rawPoints);
                document.getElementById('spectrumModeSelect').value = guessedMode;
                document.getElementById('reverseXToggle').checked = (guessedMode === 'ftir_trans');
            }

            setStatus('Active dataset: ' + currentDatasetName + ' (' + rawPoints.length + ' points)', false);
            recomputeAll();
        }

        function applyMovingAverage(points, windowSize) {
            if (windowSize <= 1 || points.length < windowSize) {
                return points.map(p => ({ x: p.x, y: p.y }));
            }
            const half = Math.floor(windowSize / 2);
            return points.map((p, idx) => {
                let sum = 0, count = 0;
                for (let j = Math.max(0, idx - half); j <= Math.min(points.length - 1, idx + half); j++) {
                    sum += points[j].y;
                    count++;
                }
                return { x: p.x, y: sum / count };
            });
        }

        function detectSpectralFeatures(points, findMinima) {
            if (points.length < 3) return [];
            const ys = points.map(p => p.y);
            const yMin = Math.min(...ys);
            const yMax = Math.max(...ys);
            const span = Math.max(yMax - yMin, 1e-9);
            const features = [];

            for (let i = 1; i < points.length - 1; i++) {
                const prev = points[i - 1].y;
                const curr = points[i].y;
                const next = points[i + 1].y;
                const isFeature = findMinima
                    ? (curr < prev && curr <= next && (yMax - curr) / span >= 0.08)
                    : (curr > prev && curr >= next && (curr - yMin) / span >= 0.08);
                if (isFeature) {
                    features.push(points[i]);
                }
            }

            features.sort((a, b) => findMinima ? (a.y - b.y) : (b.y - a.y));
            return features.slice(0, 8);
        }

        function classifyRegion(x, mode) {
            if (mode === 'ftir_trans') {
                if (x >= 3100) return 'O–H / N–H Stretch';
                if (x >= 2800) return 'C–H Stretch';
                if (x >= 1650 && x <= 1780) return 'C=O Carbonyl Stretch';
                if (x >= 1400) return 'C–H / C=C Bending';
                if (x >= 1000) return 'C–O / Si–O Stretch';
                return 'Fingerprint Region';
            }
            if (mode === 'uvvis_abs' || mode === 'uvvis_trans') {
                if (x < 280) return 'UV-C';
                if (x < 315) return 'UV-B';
                if (x < 400) return 'UV-A';
                if (x < 450) return 'Visible (Violet)';
                if (x < 495) return 'Visible (Blue)';
                if (x < 570) return 'Visible (Green)';
                if (x < 590) return 'Visible (Yellow)';
                if (x < 620) return 'Visible (Orange)';
                if (x <= 750) return 'Visible (Red)';
                return 'Near-Infrared (NIR)';
            }
            return 'Spectral Feature';
        }

        function getModeAxisLabels(mode) {
            if (mode === 'uvvis_abs') return { x: 'Wavelength (nm)', y: 'Absorbance (a.u.)', isTrans: false, isUvVis: true };
            if (mode === 'uvvis_trans') return { x: 'Wavelength (nm)', y: 'Transmittance (%)', isTrans: true, isUvVis: true };
            if (mode === 'ftir_trans') return { x: 'Wavenumber (cm⁻¹)', y: 'Transmittance (%)', isTrans: true, isUvVis: false };
            return { x: currentXLabel || 'X', y: currentYLabel || 'Intensity', isTrans: false, isUvVis: false };
        }

        function recomputeAll() {
            if (rawPoints.length < 2) return;
            const mode = document.getElementById('spectrumModeSelect').value;
            const smoothWindow = parseInt(document.getElementById('smoothingSelect').value, 10) || 1;
            const normalize = document.getElementById('normalizeToggle').checked;
            const reverseX = document.getElementById('reverseXToggle').checked;
            const showPeaks = document.getElementById('showPeaksToggle').checked;
            const axisMeta = getModeAxisLabels(mode);

            let pts = applyMovingAverage(rawPoints, smoothWindow);
            if (normalize) {
                const ys = pts.map(p => p.y);
                const minY = Math.min(...ys);
                const maxY = Math.max(...ys);
                const denom = Math.max(maxY - minY, 1e-9);
                pts = pts.map(p => ({ x: p.x, y: (p.y - minY) / denom }));
            }
            processedPoints = pts;
            detectedPeaks = detectSpectralFeatures(processedPoints, axisMeta.isTrans);

            // Update KPIs
            const xMin = processedPoints[0].x;
            const xMax = processedPoints[processedPoints.length - 1].x;
            document.getElementById('kpiPoints').textContent = processedPoints.length;
            document.getElementById('kpiRange').textContent = 'Range: ' + xMin.toFixed(1) + ' – ' + xMax.toFixed(1);

            const unitSuffix = mode === 'ftir_trans' ? ' cm⁻¹' : (axisMeta.isUvVis ? ' nm' : '');
            if (detectedPeaks.length > 0) {
                const top = detectedPeaks[0];
                document.getElementById('kpiMaxPeak').textContent = top.x.toFixed(1) + unitSuffix;
                document.getElementById('kpiMaxPeakSub').textContent = (axisMeta.isTrans ? 'Min T: ' : 'Max Y: ') + top.y.toFixed(3);
            } else {
                let extreme = processedPoints[0];
                for (const p of processedPoints) {
                    if (axisMeta.isTrans ? (p.y < extreme.y) : (p.y > extreme.y)) extreme = p;
                }
                document.getElementById('kpiMaxPeak').textContent = extreme.x.toFixed(1) + unitSuffix;
                document.getElementById('kpiMaxPeakSub').textContent = 'Value: ' + extreme.y.toFixed(3);
            }

            document.getElementById('spectrumChartTitle').textContent = currentDatasetName;
            document.getElementById('spectrumChartSubtitle').textContent =
                axisMeta.x + ' vs ' + (normalize ? 'Normalized ' : '') + axisMeta.y;

            renderSpectrumChart(processedPoints, showPeaks ? detectedPeaks : [], axisMeta, normalize, reverseX);
            renderPeaksTable(detectedPeaks, mode, axisMeta);
            recomputeTauc(true);
        }

        function renderSpectrumChart(points, peaks, axisMeta, normalize, reverseX) {
            const ctx = document.getElementById('spectrumCanvas').getContext('2d');
            if (spectrumChart) spectrumChart.destroy();

            const datasets = [{
                label: normalize ? 'Normalized ' + axisMeta.y : axisMeta.y,
                data: points,
                borderColor: '#7c3aed',
                backgroundColor: 'rgba(124, 58, 237, 0.12)',
                borderWidth: 2.5,
                pointRadius: points.length > 80 ? 0 : 3,
                pointHoverRadius: 5,
                fill: true,
                tension: 0.25
            }];

            if (peaks.length > 0) {
                datasets.push({
                    label: axisMeta.isTrans ? 'Absorption Troughs' : 'Detected Peaks',
                    data: peaks,
                    type: 'scatter',
                    backgroundColor: '#f59e0b',
                    borderColor: '#b45309',
                    borderWidth: 2,
                    pointRadius: 6,
                    pointHoverRadius: 8
                });
            }

            spectrumChart = new Chart(ctx, {
                type: 'line',
                data: { datasets },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    interaction: { mode: 'nearest', intersect: false },
                    plugins: {
                        legend: { display: true, position: 'top' },
                        tooltip: {
                            callbacks: {
                                label: function(c) {
                                    return c.dataset.label + ': (' + c.parsed.x.toFixed(2) + ', ' + c.parsed.y.toFixed(4) + ')';
                                }
                            }
                        }
                    },
                    scales: {
                        x: {
                            type: 'linear',
                            reverse: reverseX,
                            title: { display: true, text: axisMeta.x, font: { weight: 'bold' } },
                            grid: { color: 'rgba(148, 163, 184, 0.16)' }
                        },
                        y: {
                            title: { display: true, text: normalize ? 'Normalized Intensity (0–1)' : axisMeta.y, font: { weight: 'bold' } },
                            grid: { color: 'rgba(148, 163, 184, 0.16)' }
                        }
                    }
                }
            });
        }

        function renderPeaksTable(peaks, mode, axisMeta) {
            const tbody = document.getElementById('peaksTableBody');
            const badge = document.getElementById('peakCountBadge');
            document.getElementById('peakXHeader').textContent = axisMeta.x;
            document.getElementById('peakYHeader').textContent = axisMeta.y;
            badge.textContent = peaks.length + (peaks.length === 1 ? ' feature' : ' features');

            if (peaks.length === 0) {
                tbody.innerHTML = '<tr><td colspan="5" class="px-4 py-8 text-center text-gray-500">No prominent local peaks detected in this curve (absorption edge curves are analyzed in the Tauc Plot above).</td></tr>';
                return;
            }

            tbody.innerHTML = peaks.map((p, idx) => {
                const energy = (axisMeta.isUvVis && p.x > 0)
                    ? (1239.84193 / p.x).toFixed(3) + ' eV'
                    : (mode === 'ftir_trans' ? (p.x * 0.000123984).toFixed(4) + ' eV' : '—');
                const region = classifyRegion(p.x, mode);
                return '<tr class="border-b border-purple-100 hover:bg-purple-50/40">'
                    + '<td class="px-4 py-3 font-mono font-bold text-purple-700">' + (idx + 1) + '</td>'
                    + '<td class="px-4 py-3 font-mono font-semibold text-gray-900">' + p.x.toFixed(2) + '</td>'
                    + '<td class="px-4 py-3 font-mono text-gray-700">' + p.y.toFixed(4) + '</td>'
                    + '<td class="px-4 py-3 font-mono text-cyan-800 font-semibold">' + energy + '</td>'
                    + '<td class="px-4 py-3"><span class="px-2.5 py-1 rounded-full bg-purple-50 text-purple-700 border border-purple-100 text-xs font-semibold">' + region + '</span></td>'
                    + '</tr>';
            }).join('');
        }

        function recomputeTauc(autoSelectRange) {
            const mode = document.getElementById('spectrumModeSelect').value;
            const axisMeta = getModeAxisLabels(mode);
            const unavailable = document.getElementById('taucUnavailableNotice');
            const active = document.getElementById('taucActiveContainer');

            if (!axisMeta.isUvVis || rawPoints.length < 4) {
                unavailable.classList.remove('hidden');
                active.classList.add('hidden');
                document.getElementById('kpiBandGap').textContent = 'N/A';
                document.getElementById('kpiEdgeNm').textContent = 'UV-Vis mode required';
                document.getElementById('kpiR2').textContent = '—';
                document.getElementById('kpiFitWindow').textContent = '—';
                lastTaucFit = null;
                return;
            }

            unavailable.classList.add('hidden');
            active.classList.remove('hidden');

            const n = parseFloat(document.getElementById('taucExponentSelect').value) || 2;
            const formulaLabel = n === 2 ? '(αhν)² = B(hν − E_g)'
                : n === 0.5 ? '(αhν)^(1/2) = B(hν − E_g)'
                : n > 0.6 ? '(αhν)^(2/3) = B(hν − E_g)'
                : '(αhν)^(1/3) = B(hν − E_g)';
            document.getElementById('taucFormulaBox').textContent = formulaLabel;

            const smoothWindow = parseInt(document.getElementById('smoothingSelect').value, 10) || 1;
            const basePts = applyMovingAverage(rawPoints, smoothWindow);
            const maxY = Math.max(...basePts.map(p => p.y));

            taucPoints = [];
            for (const p of basePts) {
                if (p.x <= 0) continue;
                const hv = 1239.84193 / p.x;
                let absorbance;
                if (mode === 'uvvis_trans') {
                    const tFrac = maxY > 1.5 ? Math.max(p.y / 100.0, 0.0001) : Math.max(p.y, 0.0001);
                    absorbance = Math.max(0, -Math.log10(tFrac));
                } else {
                    absorbance = Math.max(0, p.y);
                }
                const alpha = 2.302585 * absorbance;
                const taucY = Math.pow(Math.max(0, alpha * hv), n);
                if (Number.isFinite(hv) && Number.isFinite(taucY)) {
                    taucPoints.push({ x: hv, y: taucY });
                }
            }
            taucPoints.sort((a, b) => a.x - b.x);

            if (taucPoints.length < 3) return;

            const eMinAll = taucPoints[0].x;
            const eMaxAll = taucPoints[taucPoints.length - 1].x;
            const minSlider = document.getElementById('fitMinSlider');
            const maxSlider = document.getElementById('fitMaxSlider');
            minSlider.min = eMinAll.toFixed(2);
            minSlider.max = eMaxAll.toFixed(2);
            maxSlider.min = eMinAll.toFixed(2);
            maxSlider.max = eMaxAll.toFixed(2);

            if (autoSelectRange) {
                const best = findBestLinearWindow(taucPoints);
                minSlider.value = best.minE.toFixed(2);
                maxSlider.value = best.maxE.toFixed(2);
            }

            renderTaucWithCurrentSliders(n);
        }

        function linearRegression(subset) {
            const k = subset.length;
            if (k < 2) return null;
            let sumX = 0, sumY = 0, sumXY = 0, sumXX = 0;
            for (const p of subset) {
                sumX += p.x;
                sumY += p.y;
                sumXY += p.x * p.y;
                sumXX += p.x * p.x;
            }
            const denom = k * sumXX - sumX * sumX;
            if (Math.abs(denom) < 1e-12) return null;
            const m = (k * sumXY - sumX * sumY) / denom;
            const c = (sumY - m * sumX) / k;
            const meanY = sumY / k;
            let ssTot = 0, ssRes = 0;
            for (const p of subset) {
                const pred = m * p.x + c;
                ssTot += (p.y - meanY) * (p.y - meanY);
                ssRes += (p.y - pred) * (p.y - pred);
            }
            const r2 = ssTot > 1e-12 ? Math.max(0, 1 - ssRes / ssTot) : 0;
            const eg = m > 1e-9 ? (-c / m) : NaN;
            return { m, c, r2, eg };
        }

        function findBestLinearWindow(pts) {
            const maxY = Math.max(...pts.map(p => p.y));
            const minEAll = pts[0].x;
            const maxEAll = pts[pts.length - 1].x;
            let bestScore = -1;
            let bestRange = { minE: minEAll + (maxEAll - minEAll) * 0.55, maxE: maxEAll * 0.92 };

            const minPts = Math.min(4, pts.length);
            const maxPts = Math.min(7, pts.length);

            for (let start = 0; start < pts.length - minPts + 1; start++) {
                for (let len = minPts; len <= maxPts && start + len <= pts.length; len++) {
                    const sub = pts.slice(start, start + len);
                    const subMaxY = Math.max(...sub.map(p => p.y));
                    const subMinY = Math.min(...sub.map(p => p.y));
                    if (subMaxY < maxY * 0.25 || (subMaxY - subMinY) < maxY * 0.15) continue;

                    const reg = linearRegression(sub);
                    if (!reg || reg.m <= 0 || !Number.isFinite(reg.eg)) continue;
                    if (reg.eg <= 0.2 || reg.eg >= maxEAll) continue;

                    const slopeNorm = (subMaxY - subMinY) / Math.max(maxY, 1e-9);
                    const score = Math.pow(reg.r2, 3) * slopeNorm * (1 + len * 0.05);
                    if (score > bestScore) {
                        bestScore = score;
                        bestRange = { minE: sub[0].x, maxE: sub[sub.length - 1].x };
                    }
                }
            }
            return bestRange;
        }

        function autoFitTauc() {
            if (taucPoints.length < 3) return;
            const best = findBestLinearWindow(taucPoints);
            document.getElementById('fitMinSlider').value = best.minE.toFixed(2);
            document.getElementById('fitMaxSlider').value = best.maxE.toFixed(2);
            onFitSliderChange();
        }

        function onFitSliderChange() {
            const n = parseFloat(document.getElementById('taucExponentSelect').value) || 2;
            renderTaucWithCurrentSliders(n);
        }

        function renderTaucWithCurrentSliders(n) {
            let minE = parseFloat(document.getElementById('fitMinSlider').value);
            let maxE = parseFloat(document.getElementById('fitMaxSlider').value);
            if (minE > maxE) {
                const tmp = minE;
                minE = maxE;
                maxE = tmp;
            }
            document.getElementById('fitMinLabel').textContent = minE.toFixed(2) + ' eV';
            document.getElementById('fitMaxLabel').textContent = maxE.toFixed(2) + ' eV';

            const subset = taucPoints.filter(p => p.x >= minE - 1e-6 && p.x <= maxE + 1e-6);
            const reg = linearRegression(subset);
            lastTaucFit = reg ? { ...reg, minE, maxE, n } : null;

            const datasets = [{
                label: 'Tauc Curve',
                data: taucPoints,
                borderColor: '#0e7490',
                backgroundColor: 'rgba(14, 116, 144, 0.12)',
                borderWidth: 2.5,
                pointRadius: taucPoints.length > 60 ? 1 : 3,
                fill: true,
                tension: 0.2
            }];

            if (reg && Number.isFinite(reg.eg) && reg.m > 0 && reg.eg > 0) {
                const maxSubX = subset[subset.length - 1].x;
                const tangent = [
                    { x: reg.eg, y: 0 },
                    { x: maxSubX, y: Math.max(0, reg.m * maxSubX + reg.c) }
                ];
                datasets.push({
                    label: 'Linear Fit (E_g = ' + reg.eg.toFixed(2) + ' eV)',
                    data: tangent,
                    borderColor: '#dc2626',
                    borderDash: [6, 4],
                    borderWidth: 2.5,
                    pointRadius: 5,
                    pointBackgroundColor: '#dc2626',
                    fill: false
                });

                const edgeNm = 1239.84193 / reg.eg;
                document.getElementById('kpiBandGap').textContent = reg.eg.toFixed(2) + ' eV';
                document.getElementById('kpiEdgeNm').textContent = 'Absorption edge: ' + edgeNm.toFixed(1) + ' nm';
                document.getElementById('kpiR2').textContent = reg.r2.toFixed(4);
                document.getElementById('kpiFitWindow').textContent = minE.toFixed(2) + ' – ' + maxE.toFixed(2) + ' eV';
            } else {
                document.getElementById('kpiBandGap').textContent = 'Adjust Range';
                document.getElementById('kpiEdgeNm').textContent = 'Select rising linear edge';
                document.getElementById('kpiR2').textContent = '—';
                document.getElementById('kpiFitWindow').textContent = minE.toFixed(2) + ' – ' + maxE.toFixed(2) + ' eV';
            }

            const ctx = document.getElementById('taucCanvas').getContext('2d');
            if (taucChart) taucChart.destroy();
            taucChart = new Chart(ctx, {
                type: 'line',
                data: { datasets },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    interaction: { mode: 'nearest', intersect: false },
                    plugins: { legend: { display: true, position: 'top' } },
                    scales: {
                        x: {
                            type: 'linear',
                            title: { display: true, text: 'Photon Energy hν (eV)', font: { weight: 'bold' } },
                            grid: { color: 'rgba(148, 163, 184, 0.16)' }
                        },
                        y: {
                            beginAtZero: true,
                            title: { display: true, text: n === 2 ? '(αhν)²' : '(αhν)^' + n, font: { weight: 'bold' } },
                            grid: { color: 'rgba(148, 163, 184, 0.16)' }
                        }
                    }
                }
            });
        }

        function exportChartPng(which) {
            const chart = which === 'tauc' ? taucChart : spectrumChart;
            if (!chart) {
                alert('No chart available to export yet.');
                return;
            }
            const link = document.createElement('a');
            link.download = 'omrs-' + which + '-plot.png';
            link.href = chart.toBase64Image('image/png', 1.0);
            link.click();
        }

        function exportAnalysisCsv() {
            if (processedPoints.length === 0) return;
            const rows = [
                ['OMRS Spectrum & Band-Gap Analysis Report'],
                ['Dataset', currentDatasetName],
                ['Mode', document.getElementById('spectrumModeSelect').value],
                ['Estimated Band Gap (eV)', lastTaucFit && Number.isFinite(lastTaucFit.eg) ? lastTaucFit.eg.toFixed(3) : 'N/A'],
                ['Tauc Linear Fit R2', lastTaucFit ? lastTaucFit.r2.toFixed(4) : 'N/A'],
                [],
                ['Detected Features (X)', 'Value (Y)'],
                ...detectedPeaks.map(p => [p.x.toFixed(3), p.y.toFixed(5)]),
                [],
                ['Processed X', 'Processed Y'],
                ...processedPoints.map(p => [p.x.toFixed(4), p.y.toFixed(6)])
            ];
            const csv = rows.map(r => r.map(v => '"' + String(v).replace(/"/g, '""') + '"').join(',')).join('\n');
            const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
            const link = document.createElement('a');
            link.href = URL.createObjectURL(blob);
            link.download = 'omrs-spectrum-analysis.csv';
            link.click();
        }

        // File input + Drag & drop wiring
        function handleUploadedFile(file) {
            if (!file) return;
            const reader = new FileReader();
            reader.onload = function(e) {
                document.querySelectorAll('.preset-btn').forEach(btn => btn.classList.remove('active'));
                document.getElementById('rawDataTextarea').value = e.target.result || '';
                parseAndPlotRawText(file.name, false);
            };
            reader.readAsText(file);
        }

        document.getElementById('spectrumFileInput').addEventListener('change', function(e) {
            if (e.target.files && e.target.files[0]) handleUploadedFile(e.target.files[0]);
        });

        const dropzone = document.getElementById('spectrumDropzone');
        dropzone.addEventListener('dragover', function(e) {
            e.preventDefault();
            dropzone.classList.add('dragover');
        });
        dropzone.addEventListener('dragleave', function() {
            dropzone.classList.remove('dragover');
        });
        dropzone.addEventListener('drop', function(e) {
            e.preventDefault();
            dropzone.classList.remove('dragover');
            if (e.dataTransfer.files && e.dataTransfer.files[0]) handleUploadedFile(e.dataTransfer.files[0]);
        });

        // Initial load: preloaded OMRS attachment OR ZnO preset
        if (PRELOADED_TEST_DATA_ID) {
            loadOmrsFileById(PRELOADED_TEST_DATA_ID, PRELOADED_FILE_NAME, PRELOADED_TEST_TYPE);
        } else {
            loadPreset('zno');
        }
    </script>

<%@ include file="../common/sidebar-style.jsp" %>
</body>
</html>
