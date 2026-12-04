<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.omrs.util.HtmlUtil" %>
<%
    String scopeTitle = (String) request.getAttribute("scopeTitle");
    String scopeSubtitle = (String) request.getAttribute("scopeSubtitle");
    int totalExperiments = request.getAttribute("totalExperiments") instanceof Integer ? (Integer) request.getAttribute("totalExperiments") : 0;
    int approvedCount = request.getAttribute("approvedCount") instanceof Integer ? (Integer) request.getAttribute("approvedCount") : 0;
    int pendingCount = request.getAttribute("pendingCount") instanceof Integer ? (Integer) request.getAttribute("pendingCount") : 0;
    int draftCount = request.getAttribute("draftCount") instanceof Integer ? (Integer) request.getAttribute("draftCount") : 0;
    int rejectedCount = request.getAttribute("rejectedCount") instanceof Integer ? (Integer) request.getAttribute("rejectedCount") : 0;
    int approvalRate = request.getAttribute("approvalRate") instanceof Integer ? (Integer) request.getAttribute("approvalRate") : 0;
    int uniqueMaterials = request.getAttribute("uniqueMaterials") instanceof Integer ? (Integer) request.getAttribute("uniqueMaterials") : 0;
    int quizAttempts = request.getAttribute("quizAttempts") instanceof Integer ? (Integer) request.getAttribute("quizAttempts") : 0;
    int avgQuizPct = request.getAttribute("avgQuizPct") instanceof Integer ? (Integer) request.getAttribute("avgQuizPct") : 0;
    boolean isSupervisorAnalytics = Boolean.TRUE.equals(request.getAttribute("isSupervisorAnalytics"));
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Research Analytics - OMRS</title>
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
        .chart-wrap { position: relative; height: 290px; width: 100%; }
        @media print {
            .sidebar, .omrs-mobile-menu-button, .no-print { display: none !important; }
            main { margin-left: 0 !important; padding: 0.5cm !important; }
        }
    </style>
</head>
<body class="min-h-screen">
    <div class="flex min-h-screen">
        <%@ include file="sidebar.jsp" %>

        <main class="flex-1 lg:ml-64 p-4 sm:p-6 lg:p-10 pt-20 lg:pt-10 pb-20">
            <!-- Hero -->
            <section class="hero rounded-2xl p-6 lg:p-8 mb-6">
                <div class="flex flex-col lg:flex-row lg:items-end justify-between gap-4">
                    <div>
                        <div class="inline-flex items-center gap-2 rounded-full bg-white border border-purple-200 px-3 py-1 text-xs font-bold uppercase tracking-wider text-purple-700 mb-3">
                            <i class="fas fa-chart-pie"></i>
                            Research Insights
                        </div>
                        <h1 class="text-3xl font-extrabold text-gray-900 mb-1"><%= HtmlUtil.esc(scopeTitle) %></h1>
                        <p class="text-gray-600 max-w-3xl"><%= HtmlUtil.esc(scopeSubtitle) %></p>
                    </div>
                    <div class="flex flex-wrap gap-2 no-print">
                        <a href="${pageContext.request.contextPath}/spectrum-analyzer"
                           class="px-4 py-2.5 rounded-xl bg-white border border-purple-200 hover:border-purple-400 text-purple-700 font-semibold text-sm inline-flex items-center gap-2 transition">
                            <i class="fas fa-chart-line"></i>Spectrum Analyzer
                        </a>
                        <button type="button" onclick="window.print()"
                                class="btn-primary px-4 py-2.5 rounded-xl text-sm inline-flex items-center gap-2">
                            <i class="fas fa-print"></i>Print Summary
                        </button>
                    </div>
                </div>
            </section>

            <!-- KPI Cards -->
            <section class="grid grid-cols-2 lg:grid-cols-4 gap-4 lg:gap-6 mb-6">
                <div class="surface rounded-2xl p-6">
                    <div class="flex items-center justify-between mb-3">
                        <div class="w-11 h-11 rounded-xl bg-purple-100 flex items-center justify-center">
                            <i class="fas fa-flask text-purple-600 text-lg"></i>
                        </div>
                        <span class="text-xs font-bold px-2.5 py-1 rounded-full bg-purple-100 text-purple-700">Total</span>
                    </div>
                    <p class="text-3xl font-extrabold text-gray-900"><%= totalExperiments %></p>
                    <p class="text-xs text-gray-600 mt-1 font-medium">Experiment Studies</p>
                </div>

                <div class="surface rounded-2xl p-6">
                    <div class="flex items-center justify-between mb-3">
                        <div class="w-11 h-11 rounded-xl bg-green-100 flex items-center justify-center">
                            <i class="fas fa-check-circle text-green-600 text-lg"></i>
                        </div>
                        <span class="text-xs font-bold px-2.5 py-1 rounded-full bg-green-100 text-green-700">Approval</span>
                    </div>
                    <p class="text-3xl font-extrabold text-green-700"><%= approvalRate %>%</p>
                    <p class="text-xs text-gray-600 mt-1 font-medium"><%= approvedCount %> Approved / <%= pendingCount %> Pending</p>
                </div>

                <div class="surface rounded-2xl p-6">
                    <div class="flex items-center justify-between mb-3">
                        <div class="w-11 h-11 rounded-xl bg-cyan-100 flex items-center justify-center">
                            <i class="fas fa-atom text-cyan-700 text-lg"></i>
                        </div>
                        <span class="text-xs font-bold px-2.5 py-1 rounded-full bg-cyan-100 text-cyan-800">Materials</span>
                    </div>
                    <p class="text-3xl font-extrabold text-gray-900"><%= uniqueMaterials %></p>
                    <p class="text-xs text-gray-600 mt-1 font-medium">Distinct Optical Materials</p>
                </div>

                <div class="surface rounded-2xl p-6">
                    <div class="flex items-center justify-between mb-3">
                        <div class="w-11 h-11 rounded-xl bg-amber-100 flex items-center justify-center">
                            <i class="fas fa-graduation-cap text-amber-600 text-lg"></i>
                        </div>
                        <span class="text-xs font-bold px-2.5 py-1 rounded-full bg-amber-100 text-amber-800">Quizzes</span>
                    </div>
                    <p class="text-3xl font-extrabold text-gray-900"><%= quizAttempts > 0 ? (avgQuizPct + "%") : "—" %></p>
                    <p class="text-xs text-gray-600 mt-1 font-medium"><%= quizAttempts %> Quiz Attempt<%= quizAttempts == 1 ? "" : "s" %></p>
                </div>
            </section>

            <!-- Charts Grid -->
            <div class="grid grid-cols-1 lg:grid-cols-2 gap-6 mb-6">
                <!-- Status Distribution -->
                <section class="surface rounded-2xl p-6">
                    <h2 class="text-lg font-bold text-gray-900 mb-1">Experiment Status Breakdown</h2>
                    <p class="text-xs text-gray-500 mb-4">Distribution across Approved, Pending Review, Draft, and Revision states</p>
                    <div class="chart-wrap">
                        <canvas id="statusChart"></canvas>
                    </div>
                </section>

                <!-- Top Optical Materials -->
                <section class="surface rounded-2xl p-6">
                    <h2 class="text-lg font-bold text-gray-900 mb-1">Top Optical Materials Studied</h2>
                    <p class="text-xs text-gray-500 mb-4">Number of experiment studies per optical material type</p>
                    <div class="chart-wrap">
                        <canvas id="materialsChart"></canvas>
                    </div>
                </section>

                <!-- Monthly Trend -->
                <section class="surface rounded-2xl p-6">
                    <h2 class="text-lg font-bold text-gray-900 mb-1">Monthly Research Activity</h2>
                    <p class="text-xs text-gray-500 mb-4">Experiment timeline grouped by month</p>
                    <div class="chart-wrap">
                        <canvas id="monthlyChart"></canvas>
                    </div>
                </section>

                <!-- Characterization Methods -->
                <section class="surface rounded-2xl p-6">
                    <h2 class="text-lg font-bold text-gray-900 mb-1">Characterization Methods Usage</h2>
                    <p class="text-xs text-gray-500 mb-4">Frequency of FTIR, UV-Vis, SEM, XRD, and other techniques</p>
                    <div class="chart-wrap">
                        <canvas id="methodsChart"></canvas>
                    </div>
                </section>
            </div>

            <% if (isSupervisorAnalytics) { %>
            <section class="surface rounded-2xl p-6">
                <h2 class="text-lg font-bold text-gray-900 mb-1">Submissions by Supervised Student</h2>
                <p class="text-xs text-gray-500 mb-4">Compare experiment output across your supervised students</p>
                <div class="chart-wrap">
                    <canvas id="studentsChart"></canvas>
                </div>
            </section>
            <% } %>
        </main>
    </div>

    <script>
        const statusData = [<%= approvedCount %>, <%= pendingCount %>, <%= draftCount %>, <%= rejectedCount %>];
        const materialLabels = <%= request.getAttribute("materialLabelsJson") %>;
        const materialValues = <%= request.getAttribute("materialValuesJson") %>;
        const monthLabels = <%= request.getAttribute("monthLabelsJson") %>;
        const monthValues = <%= request.getAttribute("monthValuesJson") %>;
        const methodLabels = <%= request.getAttribute("methodLabelsJson") %>;
        const methodValues = <%= request.getAttribute("methodValuesJson") %>;

        new Chart(document.getElementById('statusChart'), {
            type: 'doughnut',
            data: {
                labels: ['Approved', 'Pending', 'Draft', 'Needs Revision'],
                datasets: [{
                    data: statusData,
                    backgroundColor: ['#22c55e', '#f59e0b', '#64748b', '#ef4444'],
                    borderWidth: 2,
                    borderColor: '#ffffff'
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                cutout: '62%',
                plugins: { legend: { position: 'bottom' } }
            }
        });

        new Chart(document.getElementById('materialsChart'), {
            type: 'bar',
            data: {
                labels: materialLabels.length ? materialLabels : ['No data'],
                datasets: [{
                    label: 'Studies',
                    data: materialValues.length ? materialValues : [0],
                    backgroundColor: 'rgba(124, 58, 237, 0.82)',
                    borderRadius: 8
                }]
            },
            options: {
                indexAxis: 'y',
                responsive: true,
                maintainAspectRatio: false,
                plugins: { legend: { display: false } },
                scales: { x: { beginAtZero: true, ticks: { precision: 0 } } }
            }
        });

        new Chart(document.getElementById('monthlyChart'), {
            type: 'line',
            data: {
                labels: monthLabels.length ? monthLabels : ['No data'],
                datasets: [{
                    label: 'Experiments',
                    data: monthValues.length ? monthValues : [0],
                    borderColor: '#0e7490',
                    backgroundColor: 'rgba(14, 116, 144, 0.14)',
                    borderWidth: 2.5,
                    fill: true,
                    tension: 0.3,
                    pointRadius: 4
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: { legend: { display: false } },
                scales: { y: { beginAtZero: true, ticks: { precision: 0 } } }
            }
        });

        new Chart(document.getElementById('methodsChart'), {
            type: 'bar',
            data: {
                labels: methodLabels.length ? methodLabels : ['No data'],
                datasets: [{
                    label: 'Uses',
                    data: methodValues.length ? methodValues : [0],
                    backgroundColor: ['#7c3aed', '#0891b2', '#d97706', '#16a34a', '#db2777', '#4f46e5', '#0d9488', '#ea580c'],
                    borderRadius: 8
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: { legend: { display: false } },
                scales: { y: { beginAtZero: true, ticks: { precision: 0 } } }
            }
        });

        <% if (isSupervisorAnalytics) { %>
        const studentLabels = <%= request.getAttribute("studentLabelsJson") %>;
        const studentValues = <%= request.getAttribute("studentValuesJson") %>;
        new Chart(document.getElementById('studentsChart'), {
            type: 'bar',
            data: {
                labels: studentLabels.length ? studentLabels : ['No students'],
                datasets: [{
                    label: 'Experiments',
                    data: studentValues.length ? studentValues : [0],
                    backgroundColor: 'rgba(79, 70, 229, 0.82)',
                    borderRadius: 8
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: { legend: { display: false } },
                scales: { y: { beginAtZero: true, ticks: { precision: 0 } } }
            }
        });
        <% } %>
    </script>

<%@ include file="sidebar-style.jsp" %>
</body>
</html>
