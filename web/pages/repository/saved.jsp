<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, java.text.SimpleDateFormat, com.omrs.model.*, com.omrs.util.HtmlUtil" %>
<%
    List<Experiment> savedExperiments = (List<Experiment>) request.getAttribute("savedExperiments");
    int savedCount = savedExperiments != null ? savedExperiments.size() : 0;
    SimpleDateFormat yearFmt = new SimpleDateFormat("yyyy");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Saved Studies - OMRS</title>
    <script src="https://cdn.tailwindcss.com"></script>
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
        .cite-tab {
            padding: 0.45rem 0.9rem;
            border-radius: 0.65rem;
            font-size: 0.8rem;
            font-weight: 700;
            color: #4b5563;
            background: #f3f4f6;
            transition: all 0.16s ease;
        }
        .cite-tab.active {
            background: #6d28d9;
            color: #ffffff;
        }
    </style>
</head>
<body class="min-h-screen">
    <div class="flex min-h-screen">
        <%@ include file="../common/sidebar.jsp" %>

        <main class="flex-1 lg:ml-64 p-4 sm:p-6 lg:p-10 pt-20 lg:pt-10 pb-20">
            <!-- Header -->
            <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4 mb-8">
                <div>
                    <div class="inline-flex items-center gap-2 rounded-full bg-amber-100 px-3 py-1 text-xs font-bold uppercase tracking-wider text-amber-800 mb-2">
                        <i class="fas fa-bookmark"></i>
                        Personal Reading List
                    </div>
                    <h1 class="text-3xl font-extrabold text-gray-900">Saved Studies</h1>
                    <p class="text-gray-600 mt-1">Your bookmarked repository experiments with 1-click APA, IEEE, and BibTeX citations.</p>
                </div>
                <a href="${pageContext.request.contextPath}/repository/browse"
                   class="btn-primary px-5 py-2.5 rounded-xl text-sm inline-flex items-center gap-2 self-start sm:self-auto">
                    <i class="fas fa-compass"></i>Browse Repository
                </a>
            </div>

            <% if (savedCount > 0) { %>
            <!-- Search Bar -->
            <div class="surface rounded-2xl p-4 mb-6 flex flex-col sm:flex-row sm:items-center justify-between gap-3">
                <div class="relative flex-1 max-w-md">
                    <i class="fas fa-search absolute left-3.5 top-1/2 -translate-y-1/2 text-purple-500 text-sm"></i>
                    <input type="text" id="savedSearchInput"
                           placeholder="Filter saved studies by title, material, or author..."
                           class="w-full pl-10 pr-4 py-2.5 rounded-xl bg-white border border-purple-200 text-sm focus:outline-none focus:border-purple-500 focus:ring-2 focus:ring-purple-200">
                </div>
                <span id="savedCountLabel" class="text-xs font-bold text-purple-700 bg-purple-50 px-3 py-1.5 rounded-full border border-purple-100">
                    <%= savedCount %> Saved <%= savedCount == 1 ? "Study" : "Studies" %>
                </span>
            </div>

            <!-- Saved Study Cards -->
            <div class="grid grid-cols-1 lg:grid-cols-2 gap-6" id="savedGrid">
                <% for (Experiment exp : savedExperiments) {
                    String expId = exp.getExperimentId() != null ? exp.getExperimentId() : "";
                    String title = exp.getTitle() != null ? exp.getTitle() : "Untitled Experiment";
                    String author = exp.getStudentName() != null ? exp.getStudentName() : "Unknown Researcher";
                    String material = exp.getMaterialType() != null ? exp.getMaterialType() : "Optical Material";
                    String dateStr = exp.getExperimentDate() != null ? String.valueOf(exp.getExperimentDate()) : "2026";
                    String yearStr = exp.getExperimentDate() != null ? yearFmt.format(exp.getExperimentDate()) : "2026";
                    String objective = exp.getStudyObjective() != null ? exp.getStudyObjective() : "";
                    String searchText = (expId + " " + title + " " + author + " " + material + " " + objective).toLowerCase();
                %>
                <article class="surface rounded-2xl p-6 flex flex-col justify-between saved-card"
                         data-search="<%= HtmlUtil.esc(searchText) %>">
                    <div>
                        <div class="flex items-start justify-between gap-3 mb-3">
                            <div class="flex flex-wrap items-center gap-2">
                                <span class="px-2.5 py-1 rounded-full bg-purple-100 text-purple-700 text-xs font-mono font-bold"><%= HtmlUtil.esc(expId) %></span>
                                <span class="px-2.5 py-1 rounded-full bg-cyan-50 text-cyan-800 border border-cyan-100 text-xs font-semibold"><%= HtmlUtil.esc(material) %></span>
                            </div>
                            <form action="${pageContext.request.contextPath}/saved-studies" method="POST" class="inline">
                                <input type="hidden" name="action" value="remove">
                                <input type="hidden" name="experimentId" value="<%= HtmlUtil.esc(expId) %>">
                                <button type="submit" class="text-amber-500 hover:text-red-600 transition p-1" title="Remove from Saved Studies">
                                    <i class="fas fa-bookmark text-lg"></i>
                                </button>
                            </form>
                        </div>

                        <h2 class="text-lg font-bold text-gray-900 mb-1.5">
                            <a href="${pageContext.request.contextPath}/repository/view/<%= HtmlUtil.esc(expId) %>" class="hover:text-purple-700 transition">
                                <%= HtmlUtil.esc(title) %>
                            </a>
                        </h2>
                        <p class="text-xs text-gray-600 mb-3">
                            <i class="fas fa-user text-purple-500 mr-1.5"></i><%= HtmlUtil.esc(author) %>
                            <span class="mx-2">•</span>
                            <i class="fas fa-calendar text-purple-500 mr-1.5"></i><%= HtmlUtil.esc(dateStr) %>
                        </p>
                        <% if (!objective.trim().isEmpty()) { %>
                        <p class="text-sm text-gray-700 line-clamp-2 mb-4"><%= HtmlUtil.esc(objective) %></p>
                        <% } %>
                    </div>

                    <div class="pt-4 border-t border-purple-100 flex flex-wrap items-center gap-2">
                        <a href="${pageContext.request.contextPath}/repository/view/<%= HtmlUtil.esc(expId) %>"
                           class="btn-primary px-3.5 py-2 rounded-lg text-xs inline-flex items-center gap-1.5">
                            <i class="fas fa-eye"></i>View Study
                        </a>
                        <button type="button"
                                data-id="<%= HtmlUtil.esc(expId) %>"
                                data-title="<%= HtmlUtil.esc(title) %>"
                                data-author="<%= HtmlUtil.esc(author) %>"
                                data-material="<%= HtmlUtil.esc(material) %>"
                                data-year="<%= HtmlUtil.esc(yearStr) %>"
                                data-date="<%= HtmlUtil.esc(dateStr) %>"
                                onclick="openCitationModalFromBtn(this)"
                                class="px-3.5 py-2 rounded-lg bg-purple-50 hover:bg-purple-100 text-purple-700 border border-purple-200 text-xs font-bold inline-flex items-center gap-1.5 transition">
                            <i class="fas fa-quote-left"></i>Cite (APA / IEEE / BibTeX)
                        </button>
                        <a href="${pageContext.request.contextPath}/experiment/report/<%= HtmlUtil.esc(expId) %>"
                           class="px-3.5 py-2 rounded-lg bg-gray-100 hover:bg-gray-200 text-gray-800 text-xs font-semibold inline-flex items-center gap-1.5 transition">
                            <i class="fas fa-print"></i>PDF Report
                        </a>
                    </div>
                </article>
                <% } %>
            </div>
            <% } else { %>
            <div class="surface rounded-2xl p-16 text-center">
                <div class="w-16 h-16 rounded-full bg-amber-100 flex items-center justify-center mx-auto mb-4">
                    <i class="far fa-bookmark text-amber-600 text-2xl"></i>
                </div>
                <h2 class="text-xl font-bold text-gray-900 mb-2">No saved studies yet</h2>
                <p class="text-gray-600 text-sm max-w-md mx-auto mb-6">
                    Open any approved experiment in the Repository and click <strong>Save Study</strong> to build your personal reference list.
                </p>
                <a href="${pageContext.request.contextPath}/repository/browse" class="btn-primary px-6 py-3 rounded-xl text-sm inline-flex items-center gap-2">
                    <i class="fas fa-database"></i>Explore Repository
                </a>
            </div>
            <% } %>
        </main>
    </div>

    <!-- Citation Modal -->
    <div id="citationModal" class="hidden fixed inset-0 z-50 bg-slate-900/50 backdrop-blur-sm flex items-center justify-center p-4" onclick="if(event.target===this) closeCitationModal()">
        <div class="bg-white rounded-2xl border border-purple-200 shadow-2xl max-w-xl w-full p-6">
            <div class="flex items-center justify-between mb-4">
                <h3 class="text-lg font-bold text-gray-900"><i class="fas fa-quote-left text-purple-600 mr-2"></i>Citation Generator</h3>
                <button type="button" onclick="closeCitationModal()" class="text-gray-500 hover:text-gray-800 p-1"><i class="fas fa-times"></i></button>
            </div>
            <div class="flex gap-2 mb-4">
                <button type="button" class="cite-tab active" data-style="apa" onclick="switchCitationTab('apa')">APA 7th</button>
                <button type="button" class="cite-tab" data-style="ieee" onclick="switchCitationTab('ieee')">IEEE</button>
                <button type="button" class="cite-tab" data-style="bibtex" onclick="switchCitationTab('bibtex')">BibTeX</button>
            </div>
            <pre id="citationOutput" class="bg-slate-900 text-slate-100 rounded-xl p-4 text-xs font-mono whitespace-pre-wrap leading-relaxed mb-4"></pre>
            <div class="flex items-center justify-between">
                <span id="copyConfirmMsg" class="text-xs font-bold text-green-600"></span>
                <button type="button" onclick="copyCurrentCitation()" class="btn-primary px-4 py-2 rounded-lg text-sm inline-flex items-center gap-2">
                    <i class="fas fa-copy"></i>Copy Citation
                </button>
            </div>
        </div>
    </div>

    <script>
        let currentCiteMeta = null;
        let currentCiteStyle = 'apa';

        function buildCitationText(meta, style) {
            const url = window.location.origin + '${pageContext.request.contextPath}/repository/view/' + meta.id;
            if (style === 'ieee') {
                return meta.author + ', "' + meta.title + '," Optical Materials Research System (OMRS) Repository, Universiti Malaysia Terengganu, Record ' + meta.id + ', ' + meta.date + '. [Online]. Available: ' + url;
            }
            if (style === 'bibtex') {
                const key = ('omrs_' + meta.id).replace(/[^a-zA-Z0-9_]/g, '_').toLowerCase();
                return '@misc{' + key + ',\n'
                    + '  author       = {' + meta.author + '},\n'
                    + '  title        = {{' + meta.title + '}},\n'
                    + '  year         = {' + meta.year + '},\n'
                    + '  howpublished = {OMRS Optical Materials Repository, Universiti Malaysia Terengganu},\n'
                    + '  note         = {Material: ' + meta.material + '; Record ID: ' + meta.id + '},\n'
                    + '  url          = {' + url + '}\n'
                    + '}';
            }
            return meta.author + '. (' + meta.year + '). ' + meta.title + ' [' + meta.material + ' dataset, Record ' + meta.id + ']. Optical Materials Research System (OMRS), Universiti Malaysia Terengganu. ' + url;
        }

        function openCitationModalFromBtn(btn) {
            currentCiteMeta = {
                id: btn.getAttribute('data-id'),
                title: btn.getAttribute('data-title'),
                author: btn.getAttribute('data-author'),
                material: btn.getAttribute('data-material'),
                year: btn.getAttribute('data-year'),
                date: btn.getAttribute('data-date')
            };
            switchCitationTab('apa');
            document.getElementById('copyConfirmMsg').textContent = '';
            document.getElementById('citationModal').classList.remove('hidden');
        }

        function switchCitationTab(style) {
            currentCiteStyle = style;
            document.querySelectorAll('.cite-tab').forEach(b => b.classList.toggle('active', b.getAttribute('data-style') === style));
            if (currentCiteMeta) {
                document.getElementById('citationOutput').textContent = buildCitationText(currentCiteMeta, style);
            }
        }

        function closeCitationModal() {
            document.getElementById('citationModal').classList.add('hidden');
        }

        function copyCurrentCitation() {
            const text = document.getElementById('citationOutput').textContent;
            navigator.clipboard.writeText(text).then(function() {
                document.getElementById('copyConfirmMsg').textContent = 'Copied to clipboard!';
            });
        }

        const savedSearch = document.getElementById('savedSearchInput');
        if (savedSearch) {
            savedSearch.addEventListener('input', function() {
                const q = savedSearch.value.trim().toLowerCase();
                let visible = 0;
                document.querySelectorAll('.saved-card').forEach(card => {
                    const match = !q || (card.getAttribute('data-search') || '').indexOf(q) !== -1;
                    card.style.display = match ? '' : 'none';
                    if (match) visible++;
                });
                const label = document.getElementById('savedCountLabel');
                if (label) label.textContent = visible + ' Saved ' + (visible === 1 ? 'Study' : 'Studies');
            });
        }
    </script>

<%@ include file="../common/sidebar-style.jsp" %>
</body>
</html>
