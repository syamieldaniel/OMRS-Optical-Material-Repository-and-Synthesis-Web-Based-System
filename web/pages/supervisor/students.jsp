<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, com.omrs.model.*, com.omrs.util.HtmlUtil" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Students - OMRS</title>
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
    </style>
</head>
<body class="min-h-screen">
    <%
        User user = (User) session.getAttribute("user");
        List<User> students = (List<User>) request.getAttribute("students");
        int totalStudents = students != null ? students.size() : 0;
        int approvedCount = 0;
        int pendingCount = 0;
        int rejectedCount = 0;

        if (students != null) {
            for (User s : students) {
                if ("APPROVED".equals(s.getStatus())) approvedCount++;
                else if ("PENDING".equals(s.getStatus())) pendingCount++;
                else if ("REJECTED".equals(s.getStatus())) rejectedCount++;
            }
        }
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
        <main class="flex-1 lg:ml-64 p-6 lg:p-10 pt-20 lg:pt-10 pb-24 lg:pb-10">
            <!-- Page Header -->
            <div class="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4 mb-8">
                <div>
                    <h1 class="text-3xl font-extrabold text-gray-900 mb-1">My Students</h1>
                    <p class="text-gray-600 font-medium">View, search, and manage your supervised students</p>
                </div>
                <% if (pendingCount > 0) { %>
                <a href="${pageContext.request.contextPath}/supervisor/applications"
                   class="btn-primary px-5 py-2.5 rounded-xl text-sm inline-flex items-center gap-2 self-start sm:self-auto">
                    <i class="fas fa-user-clock"></i>
                    <span>Review <%= pendingCount %> Pending Application<%= pendingCount == 1 ? "" : "s" %></span>
                </a>
                <% } %>
            </div>

            <!-- Status Summary Cards (clickable filters) -->
            <div class="grid grid-cols-2 lg:grid-cols-4 gap-4 lg:gap-6 mb-8">
                <button type="button" onclick="setStudentFilter('ALL')" data-stat-filter="ALL" class="stat-card stat-active glass rounded-2xl p-6">
                    <div class="flex items-center justify-between w-full mb-4">
                        <div class="w-12 h-12 rounded-xl bg-purple-100 flex items-center justify-center">
                            <i class="fas fa-users text-purple-600 text-xl"></i>
                        </div>
                        <span class="text-purple-700 text-xs font-semibold bg-purple-100 px-2.5 py-1 rounded-full">Total</span>
                    </div>
                    <p class="text-3xl font-extrabold text-gray-900"><%= totalStudents %></p>
                    <p class="text-gray-600 text-sm mt-1 font-medium">All Students</p>
                </button>

                <button type="button" onclick="setStudentFilter('APPROVED')" data-stat-filter="APPROVED" class="stat-card glass rounded-2xl p-6">
                    <div class="flex items-center justify-between w-full mb-4">
                        <div class="w-12 h-12 rounded-xl bg-green-100 flex items-center justify-center">
                            <i class="fas fa-check-circle text-green-600 text-xl"></i>
                        </div>
                        <span class="text-green-700 text-xs font-semibold bg-green-100 px-2.5 py-1 rounded-full">Approved</span>
                    </div>
                    <p class="text-3xl font-extrabold text-gray-900"><%= approvedCount %></p>
                    <p class="text-gray-600 text-sm mt-1 font-medium">Active Students</p>
                </button>

                <button type="button" onclick="setStudentFilter('PENDING')" data-stat-filter="PENDING" class="stat-card glass rounded-2xl p-6">
                    <div class="flex items-center justify-between w-full mb-4">
                        <div class="w-12 h-12 rounded-xl bg-amber-100 flex items-center justify-center">
                            <i class="fas fa-clock text-amber-600 text-xl"></i>
                        </div>
                        <span class="text-amber-700 text-xs font-semibold bg-amber-100 px-2.5 py-1 rounded-full">Pending</span>
                    </div>
                    <p class="text-3xl font-extrabold text-gray-900"><%= pendingCount %></p>
                    <p class="text-gray-600 text-sm mt-1 font-medium">Awaiting Approval</p>
                </button>

                <button type="button" onclick="setStudentFilter('REJECTED')" data-stat-filter="REJECTED" class="stat-card glass rounded-2xl p-6">
                    <div class="flex items-center justify-between w-full mb-4">
                        <div class="w-12 h-12 rounded-xl bg-red-100 flex items-center justify-center">
                            <i class="fas fa-times-circle text-red-600 text-xl"></i>
                        </div>
                        <span class="text-red-700 text-xs font-semibold bg-red-100 px-2.5 py-1 rounded-full">Rejected</span>
                    </div>
                    <p class="text-3xl font-extrabold text-gray-900"><%= rejectedCount %></p>
                    <p class="text-gray-600 text-sm mt-1 font-medium">Declined</p>
                </button>
            </div>

            <!-- Search & Filter Toolbar -->
            <div class="glass rounded-2xl p-4 mb-6 flex flex-col lg:flex-row lg:items-center justify-between gap-4">
                <div class="relative flex-1 max-w-md">
                    <i class="fas fa-search absolute left-3.5 top-1/2 -translate-y-1/2 text-purple-500 text-sm"></i>
                    <input type="text" id="studentSearchInput"
                           placeholder="Search by name, student ID, or email..."
                           class="w-full pl-10 pr-4 py-2.5 rounded-xl bg-white border border-purple-200 text-sm text-gray-900 focus:outline-none focus:border-purple-500 focus:ring-2 focus:ring-purple-200 transition">
                </div>
                <div class="flex flex-wrap items-center gap-2">
                    <button type="button" class="omrs-filter-pill active" data-filter="ALL" onclick="setStudentFilter('ALL')">All (<%= totalStudents %>)</button>
                    <button type="button" class="omrs-filter-pill" data-filter="APPROVED" onclick="setStudentFilter('APPROVED')">Approved (<%= approvedCount %>)</button>
                    <button type="button" class="omrs-filter-pill" data-filter="PENDING" onclick="setStudentFilter('PENDING')">Pending (<%= pendingCount %>)</button>
                    <button type="button" class="omrs-filter-pill" data-filter="REJECTED" onclick="setStudentFilter('REJECTED')">Rejected (<%= rejectedCount %>)</button>
                    <span id="studentCountLabel" class="text-xs font-semibold text-gray-500 ml-1"></span>
                </div>
            </div>

            <!-- Students List -->
            <div class="glass rounded-2xl overflow-hidden">
                <div class="overflow-x-auto">
                    <table class="w-full">
                        <thead>
                            <tr class="border-b border-purple-100 bg-purple-50/60">
                                <th class="px-6 py-4 text-left text-xs font-bold text-gray-700 uppercase tracking-wider">Student ID</th>
                                <th class="px-6 py-4 text-left text-xs font-bold text-gray-700 uppercase tracking-wider">Name</th>
                                <th class="px-6 py-4 text-left text-xs font-bold text-gray-700 uppercase tracking-wider">Email</th>
                                <th class="px-6 py-4 text-left text-xs font-bold text-gray-700 uppercase tracking-wider">Status</th>
                                <th class="px-6 py-4 text-right text-xs font-bold text-gray-700 uppercase tracking-wider">Action</th>
                            </tr>
                        </thead>
                        <tbody id="studentsTableBody">
                            <% if (students != null && !students.isEmpty()) {
                                for (User s : students) {
                                    String studentDisplayName = s.getFullName() != null && !s.getFullName().trim().isEmpty()
                                            ? s.getFullName() : s.getUsername();
                                    String studentInitial = studentDisplayName != null && !studentDisplayName.isEmpty()
                                            ? studentDisplayName.substring(0, 1).toUpperCase() : "?";
                                    String studentIdText = s.getStudentId() != null ? s.getStudentId() : "N/A";
                                    String studentEmailText = s.getEmail() != null ? s.getEmail() : "N/A";
                                    String studentStatus = s.getStatus() != null ? s.getStatus() : "PENDING";
                                    String searchIndex = (studentIdText + " " + studentDisplayName + " " + studentEmailText + " " + studentStatus).toLowerCase();
                            %>
                            <tr class="table-row student-item"
                                data-status="<%= HtmlUtil.esc(studentStatus) %>"
                                data-search="<%= HtmlUtil.esc(searchIndex) %>">
                                <td class="px-6 py-4 whitespace-nowrap">
                                    <span class="text-purple-700 font-mono text-sm font-semibold"><%= HtmlUtil.esc(studentIdText) %></span>
                                </td>
                                <td class="px-6 py-4">
                                    <div class="flex items-center">
                                        <div class="w-10 h-10 rounded-full bg-gradient-to-br from-purple-500 to-indigo-600 flex items-center justify-center mr-3 shrink-0 shadow-sm">
                                            <span class="text-white font-bold text-sm"><%= HtmlUtil.esc(studentInitial) %></span>
                                        </div>
                                        <span class="text-gray-900 font-semibold"><%= HtmlUtil.esc(studentDisplayName) %></span>
                                    </div>
                                </td>
                                <td class="px-6 py-4">
                                    <span class="text-gray-700 text-sm"><%= HtmlUtil.esc(studentEmailText) %></span>
                                </td>
                                <td class="px-6 py-4 whitespace-nowrap">
                                    <span class="status-<%= HtmlUtil.esc(studentStatus) %> px-3 py-1 rounded-full text-xs">
                                        <i class="fas <%= "APPROVED".equals(studentStatus) ? "fa-check-circle" :
                                                        "PENDING".equals(studentStatus) ? "fa-clock" :
                                                        "REJECTED".equals(studentStatus) ? "fa-times-circle" : "fa-exclamation-circle" %>"></i>
                                        <%= HtmlUtil.esc(studentStatus) %>
                                    </span>
                                </td>
                                <td class="px-6 py-4 text-right whitespace-nowrap">
                                    <a href="${pageContext.request.contextPath}/supervisor/student/<%= s.getUserId() %>"
                                       class="btn-primary px-4 py-2 rounded-lg text-white text-sm font-semibold inline-flex items-center">
                                        <i class="fas fa-arrow-right mr-2"></i>View
                                    </a>
                                </td>
                            </tr>
                            <% } %>
                            <tr id="studentsNoMatchRow" class="hidden">
                                <td colspan="5" class="px-6 py-14 text-center bg-white">
                                    <div class="w-14 h-14 rounded-full bg-purple-100 flex items-center justify-center mx-auto mb-3">
                                        <i class="fas fa-search text-purple-600 text-xl"></i>
                                    </div>
                                    <p class="text-gray-900 font-semibold mb-1">No matching students found</p>
                                    <p class="text-gray-600 text-sm mb-4">Try a different keyword or clear the active status filter.</p>
                                    <button type="button" onclick="resetStudentFilters()" class="text-purple-700 font-semibold text-sm hover:underline">
                                        Reset filters
                                    </button>
                                </td>
                            </tr>
                            <% } else { %>
                            <tr>
                                <td colspan="5" class="px-6 py-16 text-center bg-white">
                                    <div class="w-16 h-16 rounded-full bg-purple-100 flex items-center justify-center mx-auto mb-4">
                                        <i class="fas fa-users text-purple-600 text-2xl"></i>
                                    </div>
                                    <p class="text-gray-900 font-semibold mb-1">No students assigned yet</p>
                                    <p class="text-gray-600 text-sm">Students who register under your supervision will appear here.</p>
                                </td>
                            </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </main>
    </div>

    <!-- Mobile Bottom Nav -->
    <nav class="lg:hidden fixed bottom-0 left-0 right-0 glass border-t border-purple-100 px-6 py-3 z-40">
        <div class="flex justify-around items-center">
            <a href="${pageContext.request.contextPath}/supervisor/dashboard" class="text-gray-700 flex flex-col items-center hover:text-purple-600">
                <i class="fas fa-home text-lg"></i>
                <span class="text-xs mt-1">Home</span>
            </a>
            <a href="${pageContext.request.contextPath}/supervisor/students" class="text-purple-700 flex flex-col items-center font-semibold">
                <i class="fas fa-users text-lg"></i>
                <span class="text-xs mt-1">Students</span>
            </a>
            <a href="${pageContext.request.contextPath}/profile" class="text-gray-700 flex flex-col items-center hover:text-purple-600">
                <i class="fas fa-user text-lg"></i>
                <span class="text-xs mt-1">Profile</span>
            </a>
        </div>
    </nav>

    <script>
        let activeStudentStatus = 'ALL';

        function applyStudentFilters() {
            const searchInput = document.getElementById('studentSearchInput');
            const query = searchInput ? searchInput.value.trim().toLowerCase() : '';
            const rows = document.querySelectorAll('.student-item');
            let visible = 0;

            rows.forEach(function(row) {
                const status = row.getAttribute('data-status') || '';
                const text = row.getAttribute('data-search') || '';
                const matchesStatus = activeStudentStatus === 'ALL' || status === activeStudentStatus;
                const matchesSearch = !query || text.indexOf(query) !== -1;
                const show = matchesStatus && matchesSearch;
                row.style.display = show ? '' : 'none';
                if (show) visible++;
            });

            const noMatch = document.getElementById('studentsNoMatchRow');
            if (noMatch) {
                noMatch.classList.toggle('hidden', visible > 0 || rows.length === 0);
            }

            const countLabel = document.getElementById('studentCountLabel');
            if (countLabel && rows.length > 0) {
                countLabel.textContent = 'Showing ' + visible + ' of ' + rows.length;
            }
        }

        function setStudentFilter(status) {
            activeStudentStatus = status;
            document.querySelectorAll('.omrs-filter-pill[data-filter]').forEach(function(pill) {
                pill.classList.toggle('active', pill.getAttribute('data-filter') === status);
            });
            document.querySelectorAll('.stat-card[data-stat-filter]').forEach(function(card) {
                card.classList.toggle('stat-active', card.getAttribute('data-stat-filter') === status);
            });
            applyStudentFilters();
        }

        function resetStudentFilters() {
            const searchInput = document.getElementById('studentSearchInput');
            if (searchInput) searchInput.value = '';
            setStudentFilter('ALL');
        }

        const studentSearchInput = document.getElementById('studentSearchInput');
        if (studentSearchInput) {
            studentSearchInput.addEventListener('input', applyStudentFilters);
        }
        applyStudentFilters();
    </script>

<%@ include file="../common/sidebar-style.jsp" %>
</body>
</html>
