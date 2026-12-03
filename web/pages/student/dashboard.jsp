<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, com.omrs.model.*, com.omrs.util.HtmlUtil" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard - OMRS</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        body { background: #f5f1ed; font-size: 15px; line-height: 1.6; color: #111827; }

        .glass {
            background: rgba(255, 255, 255, 0.90);
            backdrop-filter: blur(20px);
            border: 1px solid rgba(167, 139, 250, 0.22);
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.06);
        }

        .stat-card {
            transition: transform 0.22s ease, box-shadow 0.22s ease, border-color 0.22s ease;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            cursor: pointer;
            text-align: left;
        }
        .stat-card:hover {
            transform: translateY(-3px);
            box-shadow: 0 12px 28px rgba(109, 40, 217, 0.12);
            border-color: rgba(124, 58, 237, 0.35);
        }
        .stat-card.stat-active {
            border-color: #7c3aed;
            box-shadow: 0 0 0 2px rgba(124, 58, 237, 0.20), 0 10px 26px rgba(109, 40, 217, 0.12);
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

        .table-row {
            transition: background-color 0.18s ease;
            background: #ffffff;
            border-bottom: 1px solid rgba(168, 85, 247, 0.12);
        }
        .table-row:hover {
            background: rgba(167, 139, 250, 0.07);
        }

        .dashboard-chat {
            position: fixed;
            right: 1.5rem;
            bottom: 1.5rem;
            width: min(380px, calc(100vw - 2rem));
            z-index: 60;
        }

        .dashboard-chat-panel {
            max-height: 70vh;
            display: none;
        }

        .dashboard-chat-panel.open {
            display: block;
        }
    </style>
</head>
<body class="min-h-screen">
    <%
        User user = (User) session.getAttribute("user");
        String studentType = (String) session.getAttribute("studentType");
        boolean isFypStudent = "FYP".equals(studentType);
        String supervisorName = (String) request.getAttribute("supervisorName");
        String supervisorEmail = (String) request.getAttribute("supervisorEmail");
        List<Experiment> list = (List<Experiment>) request.getAttribute("experiments");

        int totalCount = list != null ? list.size() : 0;
        int draftCount = 0;
        int pendingCount = 0;
        int approvedCount = 0;
        int rejectedCount = 0;
        if (list != null) {
            for (Experiment item : list) {
                String st = item.getStatus();
                if ("DRAFT".equals(st)) draftCount++;
                else if ("PENDING".equals(st)) pendingCount++;
                else if ("APPROVED".equals(st)) approvedCount++;
                else if ("REJECTED".equals(st)) rejectedCount++;
            }
        }
        int approvedPct = totalCount > 0 ? Math.round((approvedCount * 100.0f) / totalCount) : 0;
        int pendingPct = totalCount > 0 ? Math.round((pendingCount * 100.0f) / totalCount) : 0;
        int draftPct = totalCount > 0 ? Math.round((draftCount * 100.0f) / totalCount) : 0;
        int rejectedPct = totalCount > 0 ? Math.max(0, 100 - approvedPct - pendingPct - draftPct) : 0;
    %>

    <div class="flex min-h-screen">

        <!-- Sidebar -->
        <%@ include file="../common/sidebar.jsp" %>

        <!-- Main Content -->
        <main class="flex-1 lg:ml-64 p-6 lg:p-10 pt-20 lg:pt-10 pb-24 lg:pb-12">
            <!-- Welcome Section -->
            <div class="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4 mb-8">
                <div>
                    <h1 class="text-3xl font-extrabold text-gray-900 mb-1">
                        Welcome, <span class="text-purple-700"><%= HtmlUtil.esc(user.getFullName() != null && !user.getFullName().isEmpty() ? user.getFullName() : user.getUsername()) %></span>
                    </h1>
                    <p class="text-gray-600 font-medium">Manage your experiment submissions and track optical research progress</p>
                </div>
                <a href="${pageContext.request.contextPath}/student/create" class="btn-primary px-5 py-3 rounded-xl text-white font-semibold text-sm inline-flex items-center gap-2 self-start sm:self-auto">
                    <i class="fas fa-plus"></i>
                    <span>New Experiment</span>
                </a>
            </div>

            <!-- Supervisor Info Card -->
            <% if (isFypStudent && supervisorName != null && !supervisorName.isEmpty()) { %>
            <div class="glass rounded-2xl p-6 mb-8 border border-purple-200">
                <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
                    <div class="flex items-center space-x-4">
                        <div class="w-12 h-12 rounded-xl bg-purple-100 flex items-center justify-center flex-shrink-0">
                            <i class="fas fa-user-tie text-purple-700 text-lg"></i>
                        </div>
                        <div>
                            <p class="text-purple-700 text-xs font-bold uppercase tracking-wider mb-0.5">Assigned Supervisor</p>
                            <h3 class="text-gray-900 text-lg font-bold"><%= HtmlUtil.esc(supervisorName) %></h3>
                            <p class="text-gray-600 text-sm mt-0.5">
                                <i class="fas fa-envelope text-purple-500 mr-2"></i><%= HtmlUtil.esc(supervisorEmail != null && !supervisorEmail.trim().isEmpty() ? supervisorEmail : "N/A") %>
                            </p>
                        </div>
                    </div>
                    <% if (supervisorEmail != null && !supervisorEmail.trim().isEmpty()) { %>
                    <a href="mailto:<%= HtmlUtil.esc(supervisorEmail) %>"
                       class="px-4 py-2 rounded-xl bg-purple-50 hover:bg-purple-100 text-purple-700 text-sm font-semibold border border-purple-200 inline-flex items-center gap-2 transition self-start sm:self-auto">
                        <i class="fas fa-paper-plane"></i>
                        <span>Email Supervisor</span>
                    </a>
                    <% } %>
                </div>
            </div>
            <% } %>

            <!-- Research Flow -->
            <div class="glass rounded-2xl p-6 mb-8">
                <div class="flex flex-col lg:flex-row lg:items-center lg:justify-between gap-4 mb-6">
                    <div>
                        <h2 class="text-xl font-bold text-gray-900">Optical Materials Research Flow</h2>
                        <p class="text-gray-600 text-sm mt-1">
                            <%= isFypStudent
                                ? "Use the modules in this order so learning, experiment data, logbook progress, supervisor review, and repository publishing stay connected."
                                : "Use the modules in this order so learning, optical constants, experiment records, and repository browsing stay connected." %>
                        </p>
                    </div>
                    <a href="${pageContext.request.contextPath}/student/create" class="btn-primary px-5 py-2.5 rounded-xl text-white font-semibold text-sm inline-flex items-center gap-2 self-start lg:self-auto">
                        <i class="fas fa-flask"></i>
                        <span>Start Study</span>
                    </a>
                </div>
                <div class="grid grid-cols-1 md:grid-cols-2 <%= isFypStudent ? "xl:grid-cols-5" : "xl:grid-cols-4" %> gap-4">
                    <a href="${pageContext.request.contextPath}/learning" class="rounded-xl border border-purple-100 bg-white p-4 hover:border-purple-400 hover:shadow-md transition">
                        <div class="w-10 h-10 rounded-lg bg-purple-50 flex items-center justify-center mb-3"><i class="fas fa-graduation-cap text-purple-600"></i></div>
                        <p class="text-xs font-bold uppercase tracking-wide text-purple-700 mb-1">1. Learn</p>
                        <h3 class="font-bold text-gray-900">Learning Materials</h3>
                        <p class="text-sm text-gray-600 mt-1.5">Review optical material concepts and take quizzes before lab work.</p>
                    </a>
                    <a href="${pageContext.request.contextPath}/student/create" class="rounded-xl border border-purple-100 bg-white p-4 hover:border-purple-400 hover:shadow-md transition">
                        <div class="w-10 h-10 rounded-lg bg-indigo-50 flex items-center justify-center mb-3"><i class="fas fa-atom text-indigo-600"></i></div>
                        <p class="text-xs font-bold uppercase tracking-wide text-indigo-700 mb-1">2. Plan</p>
                        <h3 class="font-bold text-gray-900">Experiment Study</h3>
                        <p class="text-sm text-gray-600 mt-1.5">Choose material, set concentration, and compare three sample conditions.</p>
                    </a>
                    <a href="${pageContext.request.contextPath}/optical-constants" class="rounded-xl border border-purple-100 bg-white p-4 hover:border-purple-400 hover:shadow-md transition">
                        <div class="w-10 h-10 rounded-lg bg-blue-50 flex items-center justify-center mb-3"><i class="fas fa-wave-square text-blue-600"></i></div>
                        <p class="text-xs font-bold uppercase tracking-wide text-blue-700 mb-1">3. Analyze</p>
                        <h3 class="font-bold text-gray-900">Optical Constants</h3>
                        <p class="text-sm text-gray-600 mt-1.5">Use wavelength, refractive index, and transmission values for discussion.</p>
                    </a>
                    <% if (isFypStudent) { %>
                    <a href="${pageContext.request.contextPath}/logbook/dashboard" class="rounded-xl border border-purple-100 bg-white p-4 hover:border-purple-400 hover:shadow-md transition">
                        <div class="w-10 h-10 rounded-lg bg-amber-50 flex items-center justify-center mb-3"><i class="fas fa-book-open text-amber-600"></i></div>
                        <p class="text-xs font-bold uppercase tracking-wide text-amber-700 mb-1">4. Track</p>
                        <h3 class="font-bold text-gray-900">Logbook</h3>
                        <p class="text-sm text-gray-600 mt-1.5">Record weekly preparation, testing, analysis, and supervisor guidance.</p>
                    </a>
                    <% } %>
                    <a href="${pageContext.request.contextPath}/repository" class="rounded-xl border border-purple-100 bg-white p-4 hover:border-purple-400 hover:shadow-md transition">
                        <div class="w-10 h-10 rounded-lg bg-green-50 flex items-center justify-center mb-3"><i class="fas fa-database text-green-600"></i></div>
                        <p class="text-xs font-bold uppercase tracking-wide text-green-700 mb-1"><%= isFypStudent ? "5. Share" : "4. Browse" %></p>
                        <h3 class="font-bold text-gray-900">Repository</h3>
                        <p class="text-sm text-gray-600 mt-1.5"><%= isFypStudent ? "Approved experiments become searchable research records." : "Browse approved optical material studies for references." %></p>
                    </a>
                </div>
            </div>

            <!-- Stats (responsive + clickable to filter table) -->
            <div class="grid grid-cols-2 lg:grid-cols-4 gap-4 lg:gap-6 mb-6">
                <button type="button" onclick="setExpFilter('ALL')" data-stat-filter="ALL" class="stat-card stat-active glass rounded-2xl p-6">
                    <div class="flex items-center justify-between w-full mb-4">
                        <div class="w-12 h-12 rounded-xl bg-purple-100 flex items-center justify-center">
                            <i class="fas fa-flask text-purple-600 text-xl"></i>
                        </div>
                        <span class="text-purple-700 text-xs font-semibold bg-purple-100 px-2.5 py-1 rounded-full">Total</span>
                    </div>
                    <p class="text-3xl font-extrabold text-gray-900">${total}</p>
                    <p class="text-gray-600 text-sm mt-1 font-medium">Experiments</p>
                </button>

                <button type="button" onclick="setExpFilter('DRAFT')" data-stat-filter="DRAFT" class="stat-card glass rounded-2xl p-6">
                    <div class="flex items-center justify-between w-full mb-4">
                        <div class="w-12 h-12 rounded-xl bg-slate-100 flex items-center justify-center">
                            <i class="fas fa-pencil-alt text-slate-600 text-xl"></i>
                        </div>
                        <span class="text-slate-700 text-xs font-semibold bg-slate-100 px-2.5 py-1 rounded-full">Draft</span>
                    </div>
                    <p class="text-3xl font-extrabold text-gray-900">${draft}</p>
                    <p class="text-gray-600 text-sm mt-1 font-medium">In Progress</p>
                </button>

                <button type="button" onclick="setExpFilter('PENDING')" data-stat-filter="PENDING" class="stat-card glass rounded-2xl p-6">
                    <div class="flex items-center justify-between w-full mb-4">
                        <div class="w-12 h-12 rounded-xl bg-amber-100 flex items-center justify-center">
                            <i class="fas fa-clock text-amber-600 text-xl"></i>
                        </div>
                        <span class="text-amber-700 text-xs font-semibold bg-amber-100 px-2.5 py-1 rounded-full">Pending</span>
                    </div>
                    <p class="text-3xl font-extrabold text-gray-900">${pending}</p>
                    <p class="text-gray-600 text-sm mt-1 font-medium">Awaiting Review</p>
                </button>

                <button type="button" onclick="setExpFilter('APPROVED')" data-stat-filter="APPROVED" class="stat-card glass rounded-2xl p-6">
                    <div class="flex items-center justify-between w-full mb-4">
                        <div class="w-12 h-12 rounded-xl bg-green-100 flex items-center justify-center">
                            <i class="fas fa-check text-green-600 text-xl"></i>
                        </div>
                        <span class="text-green-700 text-xs font-semibold bg-green-100 px-2.5 py-1 rounded-full">Approved</span>
                    </div>
                    <p class="text-3xl font-extrabold text-gray-900">${approved}</p>
                    <p class="text-gray-600 text-sm mt-1 font-medium">Completed</p>
                </button>
            </div>

            <% if (totalCount > 0) { %>
            <!-- Submission Progress Bar -->
            <div class="glass rounded-2xl p-5 mb-8">
                <div class="flex flex-wrap items-center justify-between gap-2 mb-3">
                    <p class="text-sm font-bold text-gray-900">Research Approval Progress</p>
                    <p class="text-xs font-semibold text-purple-700"><%= approvedPct %>% Approved (<%= approvedCount %>/<%= totalCount %>)</p>
                </div>
                <div class="w-full h-3 rounded-full bg-purple-100 overflow-hidden flex">
                    <% if (approvedPct > 0) { %><div class="bg-green-500 h-full transition-all" style="width: <%= approvedPct %>%" title="Approved: <%= approvedCount %>"></div><% } %>
                    <% if (pendingPct > 0) { %><div class="bg-amber-400 h-full transition-all" style="width: <%= pendingPct %>%" title="Pending: <%= pendingCount %>"></div><% } %>
                    <% if (draftPct > 0) { %><div class="bg-slate-400 h-full transition-all" style="width: <%= draftPct %>%" title="Draft: <%= draftCount %>"></div><% } %>
                    <% if (rejectedPct > 0) { %><div class="bg-red-400 h-full transition-all" style="width: <%= rejectedPct %>%" title="Rejected: <%= rejectedCount %>"></div><% } %>
                </div>
                <div class="flex flex-wrap gap-4 mt-3 text-xs font-medium text-gray-600">
                    <span class="inline-flex items-center gap-1.5"><span class="w-2.5 h-2.5 rounded-full bg-green-500"></span>Approved (<%= approvedCount %>)</span>
                    <span class="inline-flex items-center gap-1.5"><span class="w-2.5 h-2.5 rounded-full bg-amber-400"></span>Pending (<%= pendingCount %>)</span>
                    <span class="inline-flex items-center gap-1.5"><span class="w-2.5 h-2.5 rounded-full bg-slate-400"></span>Draft (<%= draftCount %>)</span>
                    <% if (rejectedCount > 0) { %>
                    <span class="inline-flex items-center gap-1.5"><span class="w-2.5 h-2.5 rounded-full bg-red-400"></span>Needs Revision (<%= rejectedCount %>)</span>
                    <% } %>
                </div>
            </div>
            <% } %>

            <!-- Actions & Table Header -->
            <div class="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 mb-4">
                <div>
                    <h2 class="text-xl font-bold text-gray-900">My Experiments</h2>
                    <p class="text-gray-600 text-sm">Filter by status or search across your experiment records.</p>
                </div>
            </div>

            <!-- Search & Filter Bar -->
            <div class="glass rounded-2xl p-4 mb-5 flex flex-col lg:flex-row lg:items-center justify-between gap-4">
                <div class="relative flex-1 max-w-md">
                    <i class="fas fa-search absolute left-3.5 top-1/2 -translate-y-1/2 text-purple-500 text-sm"></i>
                    <input type="text" id="expSearchInput"
                           placeholder="Search by experiment ID, title, or material..."
                           class="w-full pl-10 pr-4 py-2.5 rounded-xl bg-white border border-purple-200 text-sm text-gray-900 focus:outline-none focus:border-purple-500 focus:ring-2 focus:ring-purple-200 transition">
                </div>
                <div class="flex flex-wrap items-center gap-2">
                    <button type="button" class="omrs-filter-pill active" data-filter="ALL" onclick="setExpFilter('ALL')">All (<%= totalCount %>)</button>
                    <button type="button" class="omrs-filter-pill" data-filter="DRAFT" onclick="setExpFilter('DRAFT')">Draft (<%= draftCount %>)</button>
                    <button type="button" class="omrs-filter-pill" data-filter="PENDING" onclick="setExpFilter('PENDING')">Pending (<%= pendingCount %>)</button>
                    <button type="button" class="omrs-filter-pill" data-filter="APPROVED" onclick="setExpFilter('APPROVED')">Approved (<%= approvedCount %>)</button>
                    <% if (rejectedCount > 0) { %>
                    <button type="button" class="omrs-filter-pill" data-filter="REJECTED" onclick="setExpFilter('REJECTED')">Rejected (<%= rejectedCount %>)</button>
                    <% } %>
                    <span id="expCountLabel" class="text-xs font-semibold text-gray-500 ml-1"></span>
                </div>
            </div>

            <!-- Experiments Table -->
            <div class="glass rounded-2xl overflow-hidden">
                <div class="overflow-x-auto">
                    <table class="w-full">
                        <thead>
                            <tr class="border-b border-purple-100 bg-purple-50/60">
                                <th class="px-6 py-4 text-left text-xs font-bold text-gray-700 uppercase tracking-wider">ID</th>
                                <th class="px-6 py-4 text-left text-xs font-bold text-gray-700 uppercase tracking-wider">Title</th>
                                <th class="px-6 py-4 text-left text-xs font-bold text-gray-700 uppercase tracking-wider">Material</th>
                                <th class="px-6 py-4 text-left text-xs font-bold text-gray-700 uppercase tracking-wider">Date</th>
                                <th class="px-6 py-4 text-left text-xs font-bold text-gray-700 uppercase tracking-wider">Status</th>
                                <th class="px-6 py-4 text-left text-xs font-bold text-gray-700 uppercase tracking-wider">Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if (list != null && !list.isEmpty()) {
                                   for (Experiment e : list) {
                                       String expId = e.getExperimentId() != null ? e.getExperimentId() : "";
                                       String expTitle = e.getTitle() != null ? e.getTitle() : "Untitled Experiment";
                                       String expMaterial = e.getMaterialType() != null && !e.getMaterialType().trim().isEmpty() ? e.getMaterialType() : "Not specified";
                                       String expDate = e.getExperimentDate() != null ? String.valueOf(e.getExperimentDate()) : "-";
                                       String expStatus = e.getStatus() != null ? e.getStatus() : "DRAFT";
                                       String searchText = (expId + " " + expTitle + " " + expMaterial + " " + expStatus + " " + expDate).toLowerCase();
                            %>
                            <tr class="table-row exp-item"
                                data-status="<%= HtmlUtil.esc(expStatus) %>"
                                data-search="<%= HtmlUtil.esc(searchText) %>">
                                <td class="px-6 py-4 whitespace-nowrap">
                                    <span class="text-purple-700 font-mono text-sm font-semibold"><%= HtmlUtil.esc(expId) %></span>
                                </td>
                                <td class="px-6 py-4">
                                    <span class="text-gray-900 font-semibold"><%= HtmlUtil.esc(expTitle) %></span>
                                </td>
                                <td class="px-6 py-4">
                                    <span class="inline-flex items-center rounded-full bg-purple-50 px-3 py-1 text-xs font-semibold text-purple-700 border border-purple-100">
                                        <%= HtmlUtil.esc(expMaterial) %>
                                    </span>
                                </td>
                                <td class="px-6 py-4 whitespace-nowrap">
                                    <span class="text-gray-700 font-mono text-sm"><%= HtmlUtil.esc(expDate) %></span>
                                </td>
                                <td class="px-6 py-4 whitespace-nowrap">
                                    <span class="status-<%= HtmlUtil.esc(expStatus) %> px-3 py-1 rounded-full text-xs">
                                        <i class="fas <%= "APPROVED".equals(expStatus) ? "fa-check-circle" :
                                                        "PENDING".equals(expStatus) ? "fa-clock" :
                                                        "REJECTED".equals(expStatus) ? "fa-times-circle" : "fa-pencil-alt" %>"></i>
                                        <%= HtmlUtil.esc(expStatus) %>
                                    </span>
                                </td>
                                <td class="px-6 py-4 whitespace-nowrap">
                                    <div class="flex items-center space-x-2">
                                        <a href="${pageContext.request.contextPath}/student/view/<%= HtmlUtil.esc(expId) %>"
                                           class="action-btn w-8 h-8 rounded-lg bg-purple-50 border border-purple-100 flex items-center justify-center text-purple-700 hover:bg-purple-100 transition"
                                           title="View">
                                            <i class="fas fa-eye text-sm"></i>
                                        </a>
                                        <% if ("DRAFT".equals(expStatus) || "PENDING".equals(expStatus) || "REJECTED".equals(expStatus)) { %>
                                        <a href="${pageContext.request.contextPath}/student/edit/<%= HtmlUtil.esc(expId) %>"
                                           class="action-btn w-8 h-8 rounded-lg bg-indigo-50 border border-indigo-100 flex items-center justify-center text-indigo-700 hover:bg-indigo-100 transition"
                                           title="<%= "PENDING".equals(expStatus) ? "Update Pending Experiment" : "Edit" %>">
                                            <i class="fas fa-edit text-sm"></i>
                                        </a>
                                        <% } %>
                                        <% if ("DRAFT".equals(expStatus)) { %>
                                        <a href="${pageContext.request.contextPath}/student/delete/<%= HtmlUtil.esc(expId) %>"
                                           onclick="return confirm('Are you sure you want to delete this experiment?')"
                                           class="action-btn w-8 h-8 rounded-lg bg-red-50 border border-red-100 flex items-center justify-center text-red-600 hover:bg-red-100 transition"
                                           title="Delete">
                                            <i class="fas fa-trash text-sm"></i>
                                        </a>
                                        <% } %>
                                    </div>
                                </td>
                            </tr>
                            <% } %>
                            <tr id="expNoMatchRow" class="hidden">
                                <td colspan="6" class="px-6 py-14 text-center bg-white">
                                    <div class="w-14 h-14 rounded-full bg-purple-100 flex items-center justify-center mx-auto mb-3">
                                        <i class="fas fa-search text-purple-600 text-xl"></i>
                                    </div>
                                    <p class="text-gray-900 font-semibold mb-1">No matching experiments</p>
                                    <p class="text-gray-600 text-sm mb-4">Try a different keyword or reset the status filter.</p>
                                    <button type="button" onclick="resetExpFilters()" class="text-purple-700 font-semibold text-sm hover:underline">
                                        Reset filters
                                    </button>
                                </td>
                            </tr>
                            <% } else { %>
                            <tr>
                                <td colspan="6" class="px-6 py-16 text-center bg-white">
                                    <div class="w-16 h-16 rounded-full bg-purple-100 flex items-center justify-center mx-auto mb-4">
                                        <i class="fas fa-flask text-purple-600 text-2xl"></i>
                                    </div>
                                    <p class="text-gray-900 font-semibold mb-2">No experiments yet</p>
                                    <p class="text-gray-600 text-sm mb-4">Create your first optical material study to get started.</p>
                                    <a href="${pageContext.request.contextPath}/student/create" class="btn-primary px-5 py-2.5 rounded-xl text-white text-sm font-semibold inline-flex items-center gap-2">
                                        <i class="fas fa-plus"></i>
                                        <span>Create your first experiment</span>
                                    </a>
                                </td>
                            </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </main>
    </div>

    <div class="dashboard-chat">
        <div id="dashboardChatPanel" class="dashboard-chat-panel glass rounded-2xl overflow-hidden mb-3">
            <div class="bg-purple-600 text-white px-5 py-4 flex items-center justify-between">
                <div>
                    <p class="font-semibold">OMRS Assistant</p>
                    <p class="text-xs text-purple-100">Ask about navigation or system workflow</p>
                </div>
                <button type="button" onclick="toggleDashboardChat()" class="w-8 h-8 rounded-lg bg-white/10 hover:bg-white/20">
                    <i class="fas fa-times"></i>
                </button>
            </div>
            <div id="dashboardChatMessages" class="h-80 overflow-y-auto p-4 space-y-3 bg-purple-50">
                <div class="max-w-[88%] rounded-xl bg-white border border-purple-100 p-3 text-sm text-gray-800">
                    Hi! I can help you find pages, understand experiment status, use logbooks, browse the repository, and manage notifications.
                </div>
            </div>
            <div class="p-4 bg-white border-t border-purple-100">
                <div class="flex gap-2">
                    <input type="text" id="dashboardChatInput" class="flex-1 px-3 py-2 rounded-lg border border-purple-200 focus:outline-none focus:ring-2 focus:ring-purple-200 text-sm" placeholder="Ask about OMRS...">
                    <button type="button" id="dashboardChatSend" onclick="sendDashboardChatMessage()" class="btn-primary px-4 py-2 rounded-lg text-sm">
                        <i class="fas fa-paper-plane"></i>
                    </button>
                </div>
                <p id="dashboardChatStatus" class="hidden text-xs text-gray-600 mt-2"></p>
            </div>
        </div>
        <button type="button" onclick="toggleDashboardChat()" class="ml-auto flex items-center gap-2 rounded-full bg-purple-600 text-white px-5 py-3 shadow-lg hover:bg-purple-700 transition">
            <i class="fas fa-comments"></i>
            <span class="font-semibold">Ask OMRS</span>
        </button>
    </div>

    <script>
        const dashboardChatRole = 'STUDENT';
        const dashboardChatPage = 'Student Dashboard';
        let activeExpStatus = 'ALL';

        function applyExpFilters() {
            const searchInput = document.getElementById('expSearchInput');
            const query = searchInput ? searchInput.value.trim().toLowerCase() : '';
            const rows = document.querySelectorAll('.exp-item');
            let visible = 0;

            rows.forEach(function(row) {
                const status = row.getAttribute('data-status') || '';
                const text = row.getAttribute('data-search') || '';
                const matchesStatus = activeExpStatus === 'ALL' || status === activeExpStatus;
                const matchesSearch = !query || text.indexOf(query) !== -1;
                const show = matchesStatus && matchesSearch;
                row.style.display = show ? '' : 'none';
                if (show) visible++;
            });

            const noMatch = document.getElementById('expNoMatchRow');
            if (noMatch) {
                noMatch.classList.toggle('hidden', visible > 0 || rows.length === 0);
            }

            const countLabel = document.getElementById('expCountLabel');
            if (countLabel && rows.length > 0) {
                countLabel.textContent = 'Showing ' + visible + ' of ' + rows.length;
            }
        }

        function setExpFilter(status) {
            activeExpStatus = status;
            document.querySelectorAll('.omrs-filter-pill[data-filter]').forEach(function(pill) {
                pill.classList.toggle('active', pill.getAttribute('data-filter') === status);
            });
            document.querySelectorAll('.stat-card[data-stat-filter]').forEach(function(card) {
                card.classList.toggle('stat-active', card.getAttribute('data-stat-filter') === status);
            });
            applyExpFilters();
        }

        function resetExpFilters() {
            const searchInput = document.getElementById('expSearchInput');
            if (searchInput) searchInput.value = '';
            setExpFilter('ALL');
        }

        const expSearchInput = document.getElementById('expSearchInput');
        if (expSearchInput) {
            expSearchInput.addEventListener('input', applyExpFilters);
        }
        applyExpFilters();

        function toggleDropdown(event, dropdownId) {
            event.preventDefault();
            event.stopPropagation();
            const dropdown = document.getElementById(dropdownId);
            if (dropdown) dropdown.classList.toggle('hidden');
        }

        document.addEventListener('click', function(e) {
            if (!e.target.closest('.group')) {
                document.querySelectorAll('[id^="repo-dropdown"]').forEach(dropdown => {
                    dropdown.classList.add('hidden');
                });
            }
        });

        function toggleDashboardChat() {
            document.getElementById('dashboardChatPanel').classList.toggle('open');
        }

        function addDashboardChatBubble(message, role) {
            const messages = document.getElementById('dashboardChatMessages');
            const bubble = document.createElement('div');
            bubble.className = role === 'user'
                ? 'ml-auto max-w-[88%] rounded-xl bg-purple-600 p-3 text-sm text-white'
                : 'max-w-[88%] rounded-xl bg-white border border-purple-100 p-3 text-sm text-gray-800 whitespace-pre-wrap';
            bubble.textContent = message;
            messages.appendChild(bubble);
            messages.scrollTop = messages.scrollHeight;
        }

        async function sendDashboardChatMessage() {
            const input = document.getElementById('dashboardChatInput');
            const button = document.getElementById('dashboardChatSend');
            const status = document.getElementById('dashboardChatStatus');
            const question = input.value.trim();
            if (!question) return;

            addDashboardChatBubble(question, 'user');
            input.value = '';
            button.disabled = true;
            button.classList.add('opacity-60');
            status.classList.remove('hidden', 'text-red-500');
            status.textContent = 'Thinking...';

            const params = new URLSearchParams();
            params.append('question', question);
            params.append('role', dashboardChatRole);
            params.append('currentPage', dashboardChatPage);

            try {
                const response = await fetch('${pageContext.request.contextPath}/ai/system-chat', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
                    body: params.toString()
                });
                const data = await response.json();
                if (!response.ok || !data.success) {
                    throw new Error(data.message || 'Unable to answer right now.');
                }
                addDashboardChatBubble(data.message, 'assistant');
                status.classList.add('hidden');
            } catch (error) {
                status.classList.add('text-red-500');
                status.textContent = error.message;
            } finally {
                button.disabled = false;
                button.classList.remove('opacity-60');
            }
        }

        const dashboardChatInput = document.getElementById('dashboardChatInput');
        if (dashboardChatInput) {
            dashboardChatInput.addEventListener('keydown', function(event) {
                if (event.key === 'Enter') {
                    event.preventDefault();
                    sendDashboardChatMessage();
                }
            });
        }
    </script>

<%@ include file="../common/sidebar-style.jsp" %>
</body>
</html>
