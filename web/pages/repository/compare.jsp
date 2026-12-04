<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, com.omrs.model.*, com.omrs.util.HtmlUtil" %>
<%
    List<Experiment> available = (List<Experiment>) request.getAttribute("availableExperiments");
    List<Experiment> selected = (List<Experiment>) request.getAttribute("selectedExperiments");
    String selectedExp1 = request.getAttribute("selectedExp1") != null ? (String) request.getAttribute("selectedExp1") : "";
    String selectedExp2 = request.getAttribute("selectedExp2") != null ? (String) request.getAttribute("selectedExp2") : "";
    String selectedExp3 = request.getAttribute("selectedExp3") != null ? (String) request.getAttribute("selectedExp3") : "";
    int selCount = selected != null ? selected.size() : 0;

    // Build JSON arrays for quantitative comparison chart
    StringBuilder chartLabels = new StringBuilder("[");
    StringBuilder chartFiles = new StringBuilder("[");
    StringBuilder chartMethods = new StringBuilder("[");
    StringBuilder chartReplicates = new StringBuilder("[");
    if (selected != null) {
        for (int i = 0; i < selected.size(); i++) {
            Experiment e = selected.get(i);
            if (i > 0) {
                chartLabels.append(",");
                chartFiles.append(",");
                chartMethods.append(",");
                chartReplicates.append(",");
            }
            String lbl = (e.getExperimentId() != null ? e.getExperimentId() : "") + " (" + (e.getMaterialType() != null ? e.getMaterialType() : "Material") + ")";
            chartLabels.append("\"").append(lbl.replace("\\", "\\\\").replace("\"", "\\\"")).append("\"");
            int fileCnt = e.getTestFiles() != null ? e.getTestFiles().size() : 0;
            int methodCnt = 0;
            if (e.getCharacterizationMethods() != null && !e.getCharacterizationMethods().trim().isEmpty()) {
                for (String part : e.getCharacterizationMethods().split("[,;/]+")) {
                    if (!part.trim().isEmpty()) methodCnt++;
                }
            }
            int reps = e.getReplicateCount() != null ? e.getReplicateCount() : 0;
            chartFiles.append(fileCnt);
            chartMethods.append(methodCnt);
            chartReplicates.append(reps);
        }
    }
    chartLabels.append("]");
    chartFiles.append("]");
    chartMethods.append("]");
    chartReplicates.append("]");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Compare Studies - OMRS</title>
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
            background: linear-gradient(135deg, #ffffff 0%, #faf5ff 55%, #ecfeff 100%);
            border: 1px solid rgba(124, 58, 237, 0.18);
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
        }
        .cmp-table { width: 100%; border-collapse: collapse; }
        .cmp-table th, .cmp-table td {
            border-bottom: 1px solid rgba(168, 85, 247, 0.14);
            padding: 0.9rem 1rem;
            vertical-align: top;
            text-align: left;
        }
        .cmp-table tr.diff-highlight {
            background: rgba(254, 249, 195, 0.35);
        }
        @media print {
            .sidebar, .omrs-mobile-menu-button, .no-print { display: none !important; }
            main { margin-left: 0 !important; padding: 0.5cm !important; }
        }
    </style>
</head>
<body class="min-h-screen">
    <div class="flex min-h-screen">
        <%@ include file="../common/sidebar.jsp" %>

        <main class="flex-1 lg:ml-64 p-4 sm:p-6 lg:p-10 pt-20 lg:pt-10 pb-20">
            <!-- Hero Header -->
            <section class="hero rounded-2xl p-6 lg:p-8 mb-6">
                <div class="flex flex-col lg:flex-row lg:items-end justify-between gap-4">
                    <div>
                        <div class="inline-flex items-center gap-2 rounded-full bg-white border border-purple-200 px-3 py-1 text-xs font-bold uppercase tracking-wider text-purple-700 mb-3">
                            <i class="fas fa-columns"></i>
                            Comparative Analysis
                        </div>
                        <h1 class="text-3xl font-extrabold text-gray-900 mb-1">Side-by-Side Experiment Comparison</h1>
                        <p class="text-gray-600 max-w-3xl">Compare up to three optical materials studies across synthesis conditions, characterization methods, sample matrices, and findings.</p>
                    </div>
                    <% if (selCount >= 2) { %>
                    <div class="flex flex-wrap gap-2 no-print">
                        <button type="button" onclick="exportComparisonCsv()"
                                class="px-4 py-2.5 rounded-xl bg-white border border-green-200 hover:border-green-400 text-green-700 font-semibold text-sm inline-flex items-center gap-2 transition">
                            <i class="fas fa-file-csv"></i>Export CSV
                        </button>
                        <button type="button" onclick="window.print()"
                                class="btn-primary px-4 py-2.5 rounded-xl text-sm inline-flex items-center gap-2">
                            <i class="fas fa-print"></i>Print Comparison
                        </button>
                    </div>
                    <% } %>
                </div>
            </section>

            <!-- Study Selector Form -->
            <section class="surface rounded-2xl p-6 mb-6 no-print">
                <form action="${pageContext.request.contextPath}/compare" method="GET" class="grid grid-cols-1 md:grid-cols-4 gap-4 items-end">
                    <div>
                        <label class="block text-xs font-bold uppercase tracking-wider text-purple-700 mb-1.5">Study 1</label>
                        <select name="exp1" class="w-full px-3.5 py-2.5 rounded-xl bg-white border border-purple-200 text-sm focus:outline-none focus:border-purple-500">
                            <option value="">Select study...</option>
                            <% if (available != null) {
                                for (Experiment item : available) {
                                    String id = item.getExperimentId();
                                    String label = id + " — " + (item.getTitle() != null ? item.getTitle() : "Untitled") + " (" + (item.getMaterialType() != null ? item.getMaterialType() : "-") + ")";
                            %>
                            <option value="<%= HtmlUtil.esc(id) %>" <%= id.equals(selectedExp1) ? "selected" : "" %>><%= HtmlUtil.esc(label) %></option>
                            <% } } %>
                        </select>
                    </div>
                    <div>
                        <label class="block text-xs font-bold uppercase tracking-wider text-cyan-700 mb-1.5">Study 2</label>
                        <select name="exp2" class="w-full px-3.5 py-2.5 rounded-xl bg-white border border-purple-200 text-sm focus:outline-none focus:border-purple-500">
                            <option value="">Select study...</option>
                            <% if (available != null) {
                                for (Experiment item : available) {
                                    String id = item.getExperimentId();
                                    String label = id + " — " + (item.getTitle() != null ? item.getTitle() : "Untitled") + " (" + (item.getMaterialType() != null ? item.getMaterialType() : "-") + ")";
                            %>
                            <option value="<%= HtmlUtil.esc(id) %>" <%= id.equals(selectedExp2) ? "selected" : "" %>><%= HtmlUtil.esc(label) %></option>
                            <% } } %>
                        </select>
                    </div>
                    <div>
                        <label class="block text-xs font-bold uppercase tracking-wider text-amber-700 mb-1.5">Study 3 (Optional)</label>
                        <select name="exp3" class="w-full px-3.5 py-2.5 rounded-xl bg-white border border-purple-200 text-sm focus:outline-none focus:border-purple-500">
                            <option value="">None (compare 2)</option>
                            <% if (available != null) {
                                for (Experiment item : available) {
                                    String id = item.getExperimentId();
                                    String label = id + " — " + (item.getTitle() != null ? item.getTitle() : "Untitled") + " (" + (item.getMaterialType() != null ? item.getMaterialType() : "-") + ")";
                            %>
                            <option value="<%= HtmlUtil.esc(id) %>" <%= id.equals(selectedExp3) ? "selected" : "" %>><%= HtmlUtil.esc(label) %></option>
                            <% } } %>
                        </select>
                    </div>
                    <button type="submit" class="btn-primary px-5 py-2.5 rounded-xl text-sm inline-flex items-center justify-center gap-2">
                        <i class="fas fa-scale-balanced"></i>Compare Studies
                    </button>
                </form>
            </section>

            <% if (selCount >= 2) { %>
            <!-- Quantitative Overview Chart -->
            <section class="surface rounded-2xl p-6 mb-6">
                <div class="flex flex-wrap items-center justify-between gap-3 mb-4">
                    <div>
                        <h2 class="text-lg font-bold text-gray-900">Quantitative Depth Comparison</h2>
                        <p class="text-xs text-gray-500">Comparing characterization methods count, attached evidence files, and replicate counts</p>
                    </div>
                    <label class="inline-flex items-center gap-2 text-xs font-bold text-purple-700 cursor-pointer no-print">
                        <input type="checkbox" id="highlightDiffsToggle" onchange="toggleDiffHighlight()" class="accent-purple-600 rounded">
                        Highlight Rows That Differ
                    </label>
                </div>
                <div style="height: 240px; position: relative;">
                    <canvas id="compareChart"></canvas>
                </div>
            </section>

            <!-- Side-by-Side Comparison Matrix -->
            <section class="surface rounded-2xl overflow-hidden">
                <div class="overflow-x-auto">
                    <table class="cmp-table" id="comparisonMatrixTable">
                        <thead>
                            <tr class="bg-purple-50/70">
                                <th class="w-48 text-xs font-extrabold uppercase tracking-wider text-purple-800">Attribute</th>
                                <% for (Experiment e : selected) {
                                    String st = e.getStatus() != null ? e.getStatus() : "DRAFT";
                                %>
                                <th class="min-w-[240px]">
                                    <div class="flex items-center justify-between gap-2 mb-1">
                                        <span class="font-mono text-xs font-extrabold text-purple-700"><%= HtmlUtil.esc(e.getExperimentId()) %></span>
                                        <span class="status-<%= HtmlUtil.esc(st) %> px-2.5 py-0.5 rounded-full text-[11px]"><%= HtmlUtil.esc(st) %></span>
                                    </div>
                                    <p class="text-sm font-bold text-gray-900"><%= HtmlUtil.esc(e.getTitle()) %></p>
                                    <div class="flex flex-wrap gap-2 mt-2 no-print">
                                        <a href="${pageContext.request.contextPath}/experiment/report/<%= HtmlUtil.esc(e.getExperimentId()) %>"
                                           class="text-[11px] font-bold text-purple-700 hover:underline"><i class="fas fa-print mr-1"></i>PDF</a>
                                        <% if ("APPROVED".equals(st)) { %>
                                        <a href="${pageContext.request.contextPath}/repository/view/<%= HtmlUtil.esc(e.getExperimentId()) %>"
                                           class="text-[11px] font-bold text-cyan-700 hover:underline"><i class="fas fa-arrow-up-right-from-square mr-1"></i>Open</a>
                                        <% } %>
                                    </div>
                                </th>
                                <% } %>
                            </tr>
                        </thead>
                        <tbody class="text-sm">
                            <tr class="cmp-row">
                                <th class="text-xs font-bold text-gray-600 uppercase bg-gray-50/60">Researcher &amp; Date</th>
                                <% for (Experiment e : selected) { %>
                                <td class="cmp-cell">
                                    <p class="font-semibold text-gray-900"><%= HtmlUtil.esc(e.getStudentName() != null ? e.getStudentName() : "N/A") %></p>
                                    <p class="text-xs text-gray-500 font-mono"><%= HtmlUtil.esc(e.getExperimentDate() != null ? String.valueOf(e.getExperimentDate()) : "—") %></p>
                                </td>
                                <% } %>
                            </tr>
                            <tr class="cmp-row">
                                <th class="text-xs font-bold text-gray-600 uppercase bg-gray-50/60">Primary Material</th>
                                <% for (Experiment e : selected) { %>
                                <td class="cmp-cell">
                                    <span class="inline-flex items-center px-3 py-1 rounded-full bg-purple-100 text-purple-800 text-xs font-bold"><%= HtmlUtil.esc(e.getMaterialType()) %></span>
                                    <% if (e.getMaterialBType() != null && !e.getMaterialBType().trim().isEmpty()) { %>
                                    <span class="inline-flex items-center px-3 py-1 rounded-full bg-cyan-100 text-cyan-800 text-xs font-bold ml-1">vs <%= HtmlUtil.esc(e.getMaterialBType()) %></span>
                                    <% } %>
                                </td>
                                <% } %>
                            </tr>
                            <tr class="cmp-row">
                                <th class="text-xs font-bold text-gray-600 uppercase bg-gray-50/60">Concentration</th>
                                <% for (Experiment e : selected) { %>
                                <td class="cmp-cell font-mono text-gray-800"><%= HtmlUtil.esc(e.getConcentration() != null && !e.getConcentration().isEmpty() ? e.getConcentration() : "—") %></td>
                                <% } %>
                            </tr>
                            <tr class="cmp-row">
                                <th class="text-xs font-bold text-gray-600 uppercase bg-gray-50/60">Study Objective</th>
                                <% for (Experiment e : selected) { %>
                                <td class="cmp-cell text-gray-700"><%= HtmlUtil.esc(e.getStudyObjective() != null && !e.getStudyObjective().isEmpty() ? e.getStudyObjective() : "—") %></td>
                                <% } %>
                            </tr>
                            <tr class="cmp-row">
                                <th class="text-xs font-bold text-gray-600 uppercase bg-gray-50/60">Characterization Methods</th>
                                <% for (Experiment e : selected) { %>
                                <td class="cmp-cell">
                                    <% if (e.getCharacterizationMethods() != null && !e.getCharacterizationMethods().trim().isEmpty()) {
                                        for (String m : e.getCharacterizationMethods().split("[,;/]+")) {
                                            if (!m.trim().isEmpty()) { %>
                                    <span class="inline-block px-2.5 py-0.5 rounded-full bg-indigo-50 border border-indigo-200 text-indigo-700 text-xs font-bold mr-1 mb-1"><%= HtmlUtil.esc(m.trim()) %></span>
                                    <% } } } else { %>—<% } %>
                                </td>
                                <% } %>
                            </tr>
                            <tr class="cmp-row">
                                <th class="text-xs font-bold text-gray-600 uppercase bg-gray-50/60">Instrument &amp; Scan Range</th>
                                <% for (Experiment e : selected) { %>
                                <td class="cmp-cell text-xs text-gray-700">
                                    <%= HtmlUtil.esc(e.getInstrumentDetails() != null && !e.getInstrumentDetails().isEmpty() ? e.getInstrumentDetails() : "—") %>
                                    <% if (e.getScanRange() != null && !e.getScanRange().isEmpty()) { %>
                                    <div class="mt-1 font-mono text-purple-700">Range: <%= HtmlUtil.esc(e.getScanRange()) %></div>
                                    <% } %>
                                </td>
                                <% } %>
                            </tr>
                            <tr class="cmp-row">
                                <th class="text-xs font-bold text-gray-600 uppercase bg-gray-50/60">Sample 1 Condition</th>
                                <% for (Experiment e : selected) { %>
                                <td class="cmp-cell text-xs text-gray-700">
                                    <p class="font-bold text-gray-900"><%= HtmlUtil.esc(e.getSampleOneName() != null ? e.getSampleOneName() : "Sample 1") %></p>
                                    <p><%= HtmlUtil.esc(e.getSampleOneCondition() != null && !e.getSampleOneCondition().isEmpty() ? e.getSampleOneCondition() : "—") %></p>
                                </td>
                                <% } %>
                            </tr>
                            <tr class="cmp-row">
                                <th class="text-xs font-bold text-gray-600 uppercase bg-gray-50/60">Sample 2 Condition</th>
                                <% for (Experiment e : selected) { %>
                                <td class="cmp-cell text-xs text-gray-700">
                                    <p class="font-bold text-gray-900"><%= HtmlUtil.esc(e.getSampleTwoName() != null ? e.getSampleTwoName() : "Sample 2") %></p>
                                    <p><%= HtmlUtil.esc(e.getSampleTwoCondition() != null && !e.getSampleTwoCondition().isEmpty() ? e.getSampleTwoCondition() : "—") %></p>
                                </td>
                                <% } %>
                            </tr>
                            <tr class="cmp-row">
                                <th class="text-xs font-bold text-gray-600 uppercase bg-gray-50/60">Sample 3 Condition</th>
                                <% for (Experiment e : selected) { %>
                                <td class="cmp-cell text-xs text-gray-700">
                                    <p class="font-bold text-gray-900"><%= HtmlUtil.esc(e.getSampleThreeName() != null ? e.getSampleThreeName() : "Sample 3") %></p>
                                    <p><%= HtmlUtil.esc(e.getSampleThreeCondition() != null && !e.getSampleThreeCondition().isEmpty() ? e.getSampleThreeCondition() : "—") %></p>
                                </td>
                                <% } %>
                            </tr>
                            <tr class="cmp-row">
                                <th class="text-xs font-bold text-gray-600 uppercase bg-gray-50/60">Attached Data Files</th>
                                <% for (Experiment e : selected) {
                                    List<TestData> files = e.getTestFiles();
                                %>
                                <td class="cmp-cell text-xs">
                                    <% if (files != null && !files.isEmpty()) { %>
                                    <p class="font-bold text-gray-900 mb-1"><%= files.size() %> file<%= files.size() == 1 ? "" : "s" %></p>
                                    <% for (TestData td : files) {
                                        String fn = td.getFileName() != null ? td.getFileName() : "file";
                                        String low = fn.toLowerCase();
                                        boolean spectral = low.endsWith(".csv") || low.endsWith(".txt") || low.endsWith(".dat");
                                    %>
                                    <div class="mb-1 flex items-center gap-1.5">
                                        <span class="px-1.5 py-0.5 rounded bg-purple-50 text-purple-700 font-bold text-[10px]"><%= HtmlUtil.esc(td.getTestType()) %></span>
                                        <span class="truncate max-w-[140px]"><%= HtmlUtil.esc(fn) %></span>
                                        <% if (spectral) { %>
                                        <a href="${pageContext.request.contextPath}/spectrum-analyzer?testDataId=<%= HtmlUtil.esc(td.getTestDataId()) %>" class="text-purple-700 hover:underline font-bold no-print">Plot</a>
                                        <% } %>
                                    </div>
                                    <% } } else { %>
                                    <span class="text-gray-400">No files attached</span>
                                    <% } %>
                                </td>
                                <% } %>
                            </tr>
                            <tr class="cmp-row">
                                <th class="text-xs font-bold text-gray-600 uppercase bg-gray-50/60">Conclusion</th>
                                <% for (Experiment e : selected) { %>
                                <td class="cmp-cell text-xs text-gray-700"><%= HtmlUtil.esc(e.getConclusion() != null && !e.getConclusion().isEmpty() ? e.getConclusion() : "—") %></td>
                                <% } %>
                            </tr>
                            <tr class="cmp-row">
                                <th class="text-xs font-bold text-gray-600 uppercase bg-gray-50/60">Supervisor Feedback</th>
                                <% for (Experiment e : selected) { %>
                                <td class="cmp-cell text-xs text-gray-700"><%= HtmlUtil.esc(e.getFeedback() != null && !e.getFeedback().isEmpty() ? e.getFeedback() : "—") %></td>
                                <% } %>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </section>
            <% } else { %>
            <section class="surface rounded-2xl p-16 text-center">
                <div class="w-16 h-16 rounded-full bg-purple-100 flex items-center justify-center mx-auto mb-4">
                    <i class="fas fa-columns text-purple-600 text-2xl"></i>
                </div>
                <h2 class="text-xl font-bold text-gray-900 mb-2">Select at least two studies to compare</h2>
                <p class="text-gray-600 text-sm">Pick two or three experiments from the dropdown menus above and click <strong>Compare Studies</strong>.</p>
            </section>
            <% } %>
        </main>
    </div>

    <script>
        <% if (selCount >= 2) { %>
        new Chart(document.getElementById('compareChart'), {
            type: 'bar',
            data: {
                labels: <%= chartLabels.toString() %>,
                datasets: [
                    { label: 'Characterization Methods', data: <%= chartMethods.toString() %>, backgroundColor: '#7c3aed', borderRadius: 6 },
                    { label: 'Attached Data Files', data: <%= chartFiles.toString() %>, backgroundColor: '#0891b2', borderRadius: 6 },
                    { label: 'Replicate Count', data: <%= chartReplicates.toString() %>, backgroundColor: '#f59e0b', borderRadius: 6 }
                ]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: { legend: { position: 'top' } },
                scales: { y: { beginAtZero: true, ticks: { precision: 0 } } }
            }
        });
        <% } %>

        function toggleDiffHighlight() {
            const enabled = document.getElementById('highlightDiffsToggle').checked;
            document.querySelectorAll('#comparisonMatrixTable tbody tr.cmp-row').forEach(function(row) {
                if (!enabled) {
                    row.classList.remove('diff-highlight');
                    return;
                }
                const values = Array.from(row.querySelectorAll('td.cmp-cell')).map(td => td.textContent.replace(/\s+/g, ' ').trim());
                const allSame = values.every(v => v === values[0]);
                row.classList.toggle('diff-highlight', !allSame);
            });
        }

        function exportComparisonCsv() {
            const table = document.getElementById('comparisonMatrixTable');
            if (!table) return;
            const rows = [];
            table.querySelectorAll('tr').forEach(tr => {
                const cols = Array.from(tr.querySelectorAll('th, td')).map(cell => {
                    const txt = cell.textContent.replace(/\s+/g, ' ').trim();
                    return '"' + txt.replace(/"/g, '""') + '"';
                });
                rows.push(cols.join(','));
            });
            const blob = new Blob([rows.join('\n')], { type: 'text/csv;charset=utf-8;' });
            const a = document.createElement('a');
            a.href = URL.createObjectURL(blob);
            a.download = 'omrs-experiment-comparison.csv';
            a.click();
        }
    </script>

<%@ include file="../common/sidebar-style.jsp" %>
</body>
</html>
