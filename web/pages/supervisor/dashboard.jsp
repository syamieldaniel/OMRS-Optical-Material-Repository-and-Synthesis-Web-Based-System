<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, com.omrs.model.*, com.omrs.util.HtmlUtil" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Supervisor Dashboard - OMRS</title>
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

        .review-list {
            border: 1px solid rgba(168, 85, 247, 0.16);
        }

        .review-card {
            display: grid;
            grid-template-columns: minmax(170px, 1.05fr) minmax(230px, 1.45fr) minmax(150px, 0.9fr) minmax(110px, 0.7fr) minmax(105px, 0.65fr) auto;
            gap: 1.25rem;
            align-items: center;
            background: #ffffff;
            border-top: 1px solid rgba(168, 85, 247, 0.14);
            transition: background-color 0.18s ease;
        }

        .review-card:first-child {
            border-top: 0;
        }

        .review-card:hover {
            background: #fbf8ff;
        }

        .review-label {
            color: #6b7280;
            font-size: 0.7rem;
            font-weight: 700;
            letter-spacing: 0.08em;
            text-transform: uppercase;
        }

        .status-pill {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            border-radius: 999px;
            padding: 0.35rem 0.75rem;
            font-size: 0.75rem;
            font-weight: 700;
            border: 1px solid transparent;
            white-space: nowrap;
        }

        @media (max-width: 900px) {
            .review-header {
                display: none;
            }

            .review-card {
                grid-template-columns: 1fr;
                gap: 1rem;
            }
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

        @media (max-width: 1023px) {
            .dashboard-chat {
                bottom: 5.75rem;
            }
        }
    </style>
</head>
<body class="min-h-screen">
    <%
        User user = (User) session.getAttribute("user");
        List<Experiment> experiments = (List<Experiment>) request.getAttribute("experimentList");
        int totalExps = experiments != null ? experiments.size() : 0;
        int expPending = 0;
        int expApproved = 0;
        int expRejected = 0;
        int expDraft = 0;
        if (experiments != null) {
            for (Experiment item : experiments) {
                String st = item.getStatus();
                if ("PENDING".equals(st)) expPending++;
                else if ("APPROVED".equals(st)) expApproved++;
                else if ("REJECTED".equals(st)) expRejected++;
                else if ("DRAFT".equals(st)) expDraft++;
            }
        }
        String reviewSuccess = request.getParameter("success");
        String reviewAction = request.getParameter("review");
        String reviewError = request.getParameter("error");
        String batchSuccess = request.getParameter("batchSuccess");
        String batchCount = request.getParameter("batchCount");
    %>

    <div class="flex min-h-screen">

        <!-- Sidebar -->
        <%@ include file="../common/sidebar.jsp" %>

        <!-- Mobile Header -->
        <header class="lg:hidden fixed top-0 left-0 right-0 glass z-40 px-4 py-3 pl-28">
            <div class="flex justify-between items-center">
                <div class="flex items-center space-x-2">
                    <div class="w-8 h-8 rounded-lg bg-gradient-to-br from-purple-600 to-purple-700 flex items-center justify-center">
                        <i class="fas fa-flask text-white text-sm"></i>
                    </div>
                    <span class="text-lg font-bold text-gray-900">OMRS</span>
                </div>
                <a href="${pageContext.request.contextPath}/logout" class="text-gray-700 hover:text-red-600 transition" title="Log out">
                    <i class="fas fa-sign-out-alt"></i>
                </a>
            </div>
        </header>

        <!-- Main Content -->
        <main class="flex-1 lg:ml-64 p-6 lg:p-10 pt-20 lg:pt-10 pb-24 lg:pb-12">

            <!-- Welcome Section -->
            <div class="mb-8">
                <h1 class="text-3xl font-extrabold text-gray-900 mb-1">
                    Welcome, <span class="bg-gradient-to-r from-purple-700 to-indigo-600 bg-clip-text text-transparent"><%= HtmlUtil.esc(user.getFullName() != null && !user.getFullName().isEmpty() ? user.getFullName() : user.getUsername()) %></span>
                </h1>
                <p class="text-gray-600 font-medium">Review student experiments, monitor progress, and manage applications</p>
            </div>

            <% if ("true".equals(batchSuccess)) { %>
            <div id="batchToast" class="mb-6 rounded-2xl border border-green-200 bg-green-50 px-5 py-4 flex items-center justify-between gap-4 text-green-800">
                <div class="flex items-center gap-3">
                    <i class="fas fa-check-double text-green-600 text-lg"></i>
                    <span class="text-sm font-semibold">
                        Batch review complete: <%= HtmlUtil.esc(batchCount != null ? batchCount : "0") %> experiment(s)
                        <%= "approve".equals(reviewAction) ? "approved and published." : "marked for revision." %> Students have been notified.
                    </span>
                </div>
                <button type="button" onclick="document.getElementById('batchToast').remove()" class="text-green-700 hover:text-green-900">
                    <i class="fas fa-times"></i>
                </button>
            </div>
            <% } else if ("true".equals(reviewSuccess)) { %>
            <div id="reviewToast" class="mb-6 rounded-2xl border border-green-200 bg-green-50 px-5 py-4 flex items-center justify-between gap-4 text-green-800">
                <div class="flex items-center gap-3">
                    <i class="fas fa-check-circle text-green-600 text-lg"></i>
                    <span class="text-sm font-semibold">
                        <%= "approve".equals(reviewAction) ? "Experiment approved and published. The student has been notified."
                            : "reject".equals(reviewAction) ? "Experiment marked for revision. The student has been notified."
                            : "Experiment review saved successfully." %>
                    </span>
                </div>
                <button type="button" onclick="document.getElementById('reviewToast').remove()" class="text-green-700 hover:text-green-900">
                    <i class="fas fa-times"></i>
                </button>
            </div>
            <% } else if (reviewError != null && !reviewError.isEmpty()) { %>
            <div id="reviewErrorToast" class="mb-6 rounded-2xl border border-red-200 bg-red-50 px-5 py-4 flex items-center justify-between gap-4 text-red-800">
                <div class="flex items-center gap-3">
                    <i class="fas fa-exclamation-circle text-red-600 text-lg"></i>
                    <span class="text-sm font-semibold">Unable to complete the review action. Please try again.</span>
                </div>
                <button type="button" onclick="document.getElementById('reviewErrorToast').remove()" class="text-red-700 hover:text-red-900">
                    <i class="fas fa-times"></i>
                </button>
            </div>
            <% } %>

            <!-- Stats (actionable cards) -->
            <div class="grid grid-cols-2 lg:grid-cols-4 gap-4 lg:gap-6 mb-8">
                <button type="button" onclick="setReviewFilter('PENDING')" data-stat-filter="PENDING" class="stat-card glass rounded-2xl p-6">
                    <div class="flex items-center justify-between w-full mb-4">
                        <div class="w-12 h-12 rounded-xl bg-amber-100 flex items-center justify-center">
                            <i class="fas fa-clock text-amber-600 text-xl"></i>
                        </div>
                        <span class="text-amber-700 text-xs font-semibold bg-amber-100 px-2.5 py-1 rounded-full">Pending</span>
                    </div>
                    <p class="text-3xl font-extrabold text-gray-900">${pendingCount}</p>
                    <p class="text-gray-600 text-sm mt-1 font-medium">Awaiting Review</p>
                </button>

                <button type="button" onclick="setReviewFilter('APPROVED')" data-stat-filter="APPROVED" class="stat-card glass rounded-2xl p-6">
                    <div class="flex items-center justify-between w-full mb-4">
                        <div class="w-12 h-12 rounded-xl bg-green-100 flex items-center justify-center">
                            <i class="fas fa-check text-green-600 text-xl"></i>
                        </div>
                        <span class="text-green-700 text-xs font-semibold bg-green-100 px-2.5 py-1 rounded-full">Approved</span>
                    </div>
                    <p class="text-3xl font-extrabold text-gray-900">${approvedCount}</p>
                    <p class="text-gray-600 text-sm mt-1 font-medium">Experiments</p>
                </button>

                <a href="${pageContext.request.contextPath}/supervisor/students" class="stat-card glass rounded-2xl p-6">
                    <div class="flex items-center justify-between w-full mb-4">
                        <div class="w-12 h-12 rounded-xl bg-purple-100 flex items-center justify-center">
                            <i class="fas fa-users text-purple-600 text-xl"></i>
                        </div>
                        <span class="text-purple-700 text-xs font-semibold bg-purple-100 px-2.5 py-1 rounded-full">Students</span>
                    </div>
                    <p class="text-3xl font-extrabold text-gray-900">${studentCount}</p>
                    <p class="text-gray-600 text-sm mt-1 font-medium">Active Students</p>
                </a>

                <a href="${pageContext.request.contextPath}/supervisor/applications" class="stat-card glass rounded-2xl p-6">
                    <div class="flex items-center justify-between w-full mb-4">
                        <div class="w-12 h-12 rounded-xl bg-indigo-100 flex items-center justify-center">
                            <i class="fas fa-user-plus text-indigo-600 text-xl"></i>
                        </div>
                        <span class="text-indigo-700 text-xs font-semibold bg-indigo-100 px-2.5 py-1 rounded-full">New</span>
                    </div>
                    <p class="text-3xl font-extrabold text-gray-900">${pendingApplications}</p>
                    <p class="text-gray-600 text-sm mt-1 font-medium">Applications</p>
                </a>
            </div>

            <!-- Experiments Table Header -->
            <div class="mb-4">
                <h2 class="text-xl font-bold text-gray-900">Student Experiments</h2>
                <p class="text-gray-600 text-sm">Search and filter experiment records from your supervised students.</p>
            </div>

            <!-- Search & Filter Toolbar -->
            <div class="glass rounded-2xl p-4 mb-5 flex flex-col lg:flex-row lg:items-center justify-between gap-4">
                <div class="relative flex-1 max-w-md">
                    <i class="fas fa-search absolute left-3.5 top-1/2 -translate-y-1/2 text-purple-500 text-sm"></i>
                    <input type="text" id="reviewSearchInput"
                           placeholder="Search by student, title, experiment ID, or material..."
                           class="w-full pl-10 pr-4 py-2.5 rounded-xl bg-white border border-purple-200 text-sm text-gray-900 focus:outline-none focus:border-purple-500 focus:ring-2 focus:ring-purple-200 transition">
                </div>
                <div class="flex flex-wrap items-center gap-2">
                    <button type="button" class="omrs-filter-pill active" data-filter="ALL" onclick="setReviewFilter('ALL')">All (<%= totalExps %>)</button>
                    <button type="button" class="omrs-filter-pill" data-filter="PENDING" onclick="setReviewFilter('PENDING')">Pending (<%= expPending %>)</button>
                    <button type="button" class="omrs-filter-pill" data-filter="APPROVED" onclick="setReviewFilter('APPROVED')">Approved (<%= expApproved %>)</button>
                    <% if (expRejected > 0) { %>
                    <button type="button" class="omrs-filter-pill" data-filter="REJECTED" onclick="setReviewFilter('REJECTED')">Rejected (<%= expRejected %>)</button>
                    <% } %>
                    <% if (expDraft > 0) { %>
                    <button type="button" class="omrs-filter-pill" data-filter="DRAFT" onclick="setReviewFilter('DRAFT')">Draft (<%= expDraft %>)</button>
                    <% } %>
                    <span id="reviewCountLabel" class="text-xs font-semibold text-gray-500 ml-1"></span>
                </div>
            </div>

            <!-- Batch Review Form & Floating Toolbar -->
            <form id="batchReviewForm" action="${pageContext.request.contextPath}/supervisor/batch-review" method="POST">
            <% if (expPending > 0) { %>
            <div id="batchReviewBar" class="hidden glass rounded-2xl p-4 mb-5 border-2 border-purple-400 bg-purple-50/90">
                <div class="flex flex-col xl:flex-row xl:items-center gap-3">
                    <div class="flex items-center gap-2 shrink-0">
                        <span id="batchSelectedCount" class="px-3 py-1 rounded-full bg-purple-700 text-white text-xs font-bold">0 selected</span>
                        <button type="button" onclick="clearBatchSelection()" class="text-xs font-semibold text-purple-700 hover:underline">Clear</button>
                    </div>
                    <select id="batchTemplateSelect" onchange="applyBatchTemplate(this.value)" class="px-3 py-2 rounded-xl bg-white border border-purple-200 text-xs font-semibold text-gray-800">
                        <option value="">Quick feedback template...</option>
                        <option value="Well-structured synthesis protocol and valid characterization data. Approved for repository publication.">Approve: Complete Protocol &amp; Data</option>
                        <option value="Excellent optical characterization and analysis. Approved.">Approve: Strong Optical Analysis</option>
                        <option value="Please attach raw spectral data (.csv/.txt) and re-submit for review.">Revision: Missing Raw Spectra</option>
                        <option value="Please clarify sample conditions and controlled variables before re-submitting.">Revision: Clarify Sample Conditions</option>
                    </select>
                    <input type="text" id="batchFeedbackInput" name="feedback" placeholder="Optional shared feedback for selected experiments..."
                           class="flex-1 px-3.5 py-2 rounded-xl bg-white border border-purple-200 text-xs text-gray-900 focus:outline-none focus:border-purple-500">
                    <div class="flex items-center gap-2 shrink-0">
                        <button type="submit" name="action" value="approve"
                                onclick="return confirmBatchAction('approve')"
                                class="px-4 py-2 rounded-xl bg-green-600 hover:bg-green-700 text-white text-xs font-bold inline-flex items-center gap-1.5 transition">
                            <i class="fas fa-check-double"></i>Batch Approve
                        </button>
                        <button type="submit" name="action" value="reject"
                                onclick="return confirmBatchAction('reject')"
                                class="px-4 py-2 rounded-xl bg-red-50 hover:bg-red-100 text-red-700 border border-red-200 text-xs font-bold inline-flex items-center gap-1.5 transition">
                            <i class="fas fa-rotate-left"></i>Batch Revision
                        </button>
                    </div>
                </div>
            </div>
            <% } %>

            <div class="glass rounded-2xl overflow-hidden review-list">
                <div class="review-header grid grid-cols-[minmax(170px,1.05fr)_minmax(230px,1.45fr)_minmax(150px,0.9fr)_minmax(110px,0.7fr)_minmax(105px,0.65fr)_auto] gap-5 px-6 py-4 border-b border-purple-200 bg-purple-50/60">
                    <span class="review-label inline-flex items-center gap-2">
                        <% if (expPending > 0) { %>
                        <input type="checkbox" id="selectAllPendingBox" onchange="toggleSelectAllPending(this.checked)" title="Select all visible pending experiments" class="accent-purple-600 w-4 h-4 rounded cursor-pointer">
                        <% } %>
                        Student
                    </span>
                    <span class="review-label">Experiment</span>
                    <span class="review-label">Material</span>
                    <span class="review-label">Date</span>
                    <span class="review-label">Status</span>
                    <span class="review-label">Action</span>
                </div>

                <% if (experiments != null && !experiments.isEmpty()) {
                       for (Experiment e : experiments) {
                           String studentName = e.getStudentName() != null && !e.getStudentName().trim().isEmpty() ? e.getStudentName() : "Student";
                           String studentIdText = e.getStudentId() != null ? e.getStudentId() : "";
                           String titleText = e.getTitle() != null ? e.getTitle() : "Untitled Experiment";
                           String expIdText = e.getExperimentId() != null ? e.getExperimentId() : "";
                           String materialName = e.getMaterialType() != null && !e.getMaterialType().trim().isEmpty() ? e.getMaterialType() : "Not specified";
                           String expDateText = e.getExperimentDate() != null ? String.valueOf(e.getExperimentDate()) : "-";
                           String status = e.getStatus() != null ? e.getStatus() : "PENDING";
                           boolean needsReview = "PENDING".equals(status);
                           String searchIndex = (studentName + " " + studentIdText + " " + titleText + " " + expIdText + " " + materialName + " " + status).toLowerCase();
                %>
                <div class="review-card review-item p-6"
                     data-status="<%= HtmlUtil.esc(status) %>"
                     data-search="<%= HtmlUtil.esc(searchIndex) %>">
                    <div class="flex items-center gap-3 min-w-0">
                        <% if (needsReview) { %>
                        <input type="checkbox" name="experimentIds" value="<%= HtmlUtil.esc(expIdText) %>"
                               onchange="updateBatchBar()"
                               class="batch-pending-checkbox accent-purple-600 w-4 h-4 rounded shrink-0 cursor-pointer"
                               title="Select for batch review">
                        <% } %>
                        <div class="w-11 h-11 rounded-full bg-gradient-to-br from-purple-500 to-indigo-600 flex items-center justify-center shrink-0 shadow-sm">
                            <span class="text-white text-sm font-bold"><%= HtmlUtil.esc(studentName.substring(0, 1).toUpperCase()) %></span>
                        </div>
                        <div class="min-w-0">
                            <p class="font-semibold text-gray-900 truncate"><%= HtmlUtil.esc(studentName) %></p>
                            <p class="text-gray-600 text-xs font-mono"><%= HtmlUtil.esc(studentIdText) %></p>
                        </div>
                    </div>
                    <div class="min-w-0">
                        <p class="font-semibold text-gray-900 truncate"><%= HtmlUtil.esc(titleText) %></p>
                        <p class="text-purple-700 text-xs font-mono mt-1 font-semibold"><%= HtmlUtil.esc(expIdText) %></p>
                    </div>
                    <div>
                        <span class="inline-flex max-w-full items-center rounded-full bg-purple-50 px-3 py-1 text-xs font-semibold text-purple-700 border border-purple-100">
                            <span class="truncate"><%= HtmlUtil.esc(materialName) %></span>
                        </span>
                    </div>
                    <div>
                        <span class="text-gray-700 font-mono text-sm whitespace-nowrap"><%= HtmlUtil.esc(expDateText) %></span>
                    </div>
                    <div>
                        <span class="status-pill status-<%= HtmlUtil.esc(status) %>"><%= HtmlUtil.esc(status) %></span>
                    </div>
                    <div class="flex justify-start lg:justify-end">
                        <a href="${pageContext.request.contextPath}/supervisor/review/<%= HtmlUtil.esc(expIdText) %>"
                           class="btn-primary px-5 py-2.5 rounded-lg text-white text-sm font-semibold inline-flex items-center justify-center whitespace-nowrap">
                            <i class="fas fa-eye mr-2"></i><%= needsReview ? "Review" : "View" %>
                        </a>
                    </div>
                </div>
                <% } %>
                <div id="reviewNoMatchRow" class="hidden px-6 py-14 text-center bg-white">
                    <div class="w-14 h-14 rounded-full bg-purple-100 flex items-center justify-center mx-auto mb-3">
                        <i class="fas fa-search text-purple-600 text-xl"></i>
                    </div>
                    <p class="text-gray-900 font-semibold mb-1">No matching experiments</p>
                    <p class="text-gray-600 text-sm mb-4">Try a different keyword or reset the status filter.</p>
                    <button type="button" onclick="resetReviewFilters()" class="text-purple-700 font-semibold text-sm hover:underline">
                        Reset filters
                    </button>
                </div>
                <% } else { %>
                <div class="px-6 py-16 text-center bg-white">
                    <div class="w-16 h-16 rounded-full bg-green-100 flex items-center justify-center mx-auto mb-4">
                        <i class="fas fa-check text-green-600 text-2xl"></i>
                    </div>
                    <p class="text-gray-900 font-semibold mb-2">No submitted experiments yet</p>
                    <p class="text-gray-600 text-sm">Student experiments will appear here once they create a record.</p>
                </div>
                <% } %>
            </div>
            </form>
        </main>
    </div>

    <div class="dashboard-chat">
        <div id="dashboardChatPanel" class="dashboard-chat-panel glass rounded-2xl overflow-hidden mb-3">
            <div class="bg-purple-600 text-white px-5 py-4 flex items-center justify-between">
                <div>
                    <p class="font-semibold">OMRS Assistant</p>
                    <p class="text-xs text-purple-100">Ask about navigation or supervisor workflow</p>
                </div>
                <button type="button" onclick="toggleDashboardChat()" class="w-8 h-8 rounded-lg bg-white/10 hover:bg-white/20">
                    <i class="fas fa-times"></i>
                </button>
            </div>
            <div id="dashboardChatMessages" class="h-80 overflow-y-auto p-4 space-y-3 bg-purple-50">
                <div class="max-w-[88%] rounded-xl bg-white border border-purple-100 p-3 text-sm text-gray-800">
                    Hi! I can help you find pending reviews, approve experiments, manage students, check applications, and use repository or notification pages.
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

    <!-- Mobile Bottom Nav -->
    <nav class="lg:hidden fixed bottom-0 left-0 right-0 glass border-t border-purple-100 px-6 py-3 z-40">
        <div class="flex justify-around items-center">
            <a href="${pageContext.request.contextPath}/supervisor/dashboard" class="text-purple-700 flex flex-col items-center font-semibold">
                <i class="fas fa-home text-lg"></i>
                <span class="text-xs mt-1">Home</span>
            </a>
            <a href="${pageContext.request.contextPath}/supervisor/applications" class="text-gray-700 flex flex-col items-center hover:text-purple-600">
                <i class="fas fa-user-plus text-lg"></i>
                <span class="text-xs mt-1">Applications</span>
            </a>
            <a href="${pageContext.request.contextPath}/profile" class="text-gray-700 flex flex-col items-center hover:text-purple-600">
                <i class="fas fa-user text-lg"></i>
                <span class="text-xs mt-1">Profile</span>
            </a>
        </div>
    </nav>

    <script>
        const dashboardChatRole = 'SUPERVISOR';
        const dashboardChatPage = 'Supervisor Dashboard';
        let activeReviewStatus = 'ALL';

        function applyReviewFilters() {
            const searchInput = document.getElementById('reviewSearchInput');
            const query = searchInput ? searchInput.value.trim().toLowerCase() : '';
            const items = document.querySelectorAll('.review-item');
            let visible = 0;

            items.forEach(function(item) {
                const status = item.getAttribute('data-status') || '';
                const text = item.getAttribute('data-search') || '';
                const matchesStatus = activeReviewStatus === 'ALL' || status === activeReviewStatus;
                const matchesSearch = !query || text.indexOf(query) !== -1;
                const show = matchesStatus && matchesSearch;
                item.style.display = show ? '' : 'none';
                if (show) visible++;
            });

            const noMatch = document.getElementById('reviewNoMatchRow');
            if (noMatch) {
                noMatch.classList.toggle('hidden', visible > 0 || items.length === 0);
            }

            const countLabel = document.getElementById('reviewCountLabel');
            if (countLabel && items.length > 0) {
                countLabel.textContent = 'Showing ' + visible + ' of ' + items.length;
            }
        }

        function setReviewFilter(status) {
            activeReviewStatus = status;
            document.querySelectorAll('.omrs-filter-pill[data-filter]').forEach(function(pill) {
                pill.classList.toggle('active', pill.getAttribute('data-filter') === status);
            });
            document.querySelectorAll('.stat-card[data-stat-filter]').forEach(function(card) {
                card.classList.toggle('stat-active', card.getAttribute('data-stat-filter') === status);
            });
            applyReviewFilters();
        }

        function resetReviewFilters() {
            const searchInput = document.getElementById('reviewSearchInput');
            if (searchInput) searchInput.value = '';
            setReviewFilter('ALL');
        }

        function updateBatchBar() {
            const boxes = document.querySelectorAll('.batch-pending-checkbox:checked');
            const bar = document.getElementById('batchReviewBar');
            const label = document.getElementById('batchSelectedCount');
            if (bar) bar.classList.toggle('hidden', boxes.length === 0);
            if (label) label.textContent = boxes.length + ' selected';
        }

        function toggleSelectAllPending(checked) {
            document.querySelectorAll('.review-item').forEach(function(item) {
                if (item.style.display === 'none') return;
                const box = item.querySelector('.batch-pending-checkbox');
                if (box) box.checked = checked;
            });
            updateBatchBar();
        }

        function clearBatchSelection() {
            document.querySelectorAll('.batch-pending-checkbox').forEach(function(box) { box.checked = false; });
            const allBox = document.getElementById('selectAllPendingBox');
            if (allBox) allBox.checked = false;
            updateBatchBar();
        }

        function applyBatchTemplate(val) {
            const input = document.getElementById('batchFeedbackInput');
            if (input && val) input.value = val;
        }

        function confirmBatchAction(action) {
            const count = document.querySelectorAll('.batch-pending-checkbox:checked').length;
            if (count === 0) return false;
            const verb = action === 'approve' ? 'approve' : 'request revisions on';
            return confirm('Are you sure you want to ' + verb + ' ' + count + ' selected experiment(s)?');
        }

        const reviewSearchInput = document.getElementById('reviewSearchInput');
        if (reviewSearchInput) {
            reviewSearchInput.addEventListener('input', applyReviewFilters);
        }
        applyReviewFilters();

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
