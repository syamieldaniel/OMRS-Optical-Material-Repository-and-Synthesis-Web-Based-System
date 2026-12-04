<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, java.text.SimpleDateFormat, com.omrs.model.*, com.omrs.util.HtmlUtil" %>
<%
    Experiment exp = (Experiment) request.getAttribute("experiment");
    String supervisorName = (String) request.getAttribute("supervisorName");
    SimpleDateFormat dateFmt = new SimpleDateFormat("dd MMM yyyy");
    SimpleDateFormat tsFmt = new SimpleDateFormat("dd MMM yyyy, hh:mm a");
    String generatedAt = tsFmt.format(new Date());
    String expDateStr = exp != null && exp.getExperimentDate() != null ? dateFmt.format(exp.getExperimentDate()) : "N/A";
    String status = exp != null && exp.getStatus() != null ? exp.getStatus() : "DRAFT";
    List<TestData> testFiles = exp != null ? exp.getTestFiles() : null;
    boolean isComparison = exp != null && "COMPARISON".equalsIgnoreCase(exp.getStudyType());
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Lab Report — <%= exp != null ? HtmlUtil.esc(exp.getExperimentId()) : "OMRS" %></title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        * { font-family: 'Inter', 'Segoe UI', system-ui, sans-serif; box-sizing: border-box; }
        body { background: #ede9fe; color: #111827; margin: 0; padding: 0; }
        .report-sheet {
            max-width: 900px;
            margin: 1.5rem auto 3rem;
            background: #ffffff;
            border: 1px solid #ddd6fe;
            border-radius: 1rem;
            box-shadow: 0 20px 50px rgba(76, 29, 149, 0.12);
            padding: 2.75rem 3rem;
        }
        .section-heading {
            font-size: 0.82rem;
            font-weight: 800;
            letter-spacing: 0.08em;
            text-transform: uppercase;
            color: #5b21b6;
            border-bottom: 2px solid #ede9fe;
            padding-bottom: 0.4rem;
            margin-bottom: 0.9rem;
        }
        .report-table {
            width: 100%;
            border-collapse: collapse;
            font-size: 0.875rem;
        }
        .report-table th, .report-table td {
            border: 1px solid #e5e7eb;
            padding: 0.6rem 0.8rem;
            text-align: left;
            vertical-align: top;
        }
        .report-table th {
            background: #f5f3ff;
            color: #4c1d95;
            font-weight: 700;
            font-size: 0.78rem;
            text-transform: uppercase;
            letter-spacing: 0.04em;
        }
        .status-stamp {
            display: inline-flex;
            align-items: center;
            gap: 0.4rem;
            padding: 0.35rem 0.9rem;
            border-radius: 999px;
            font-size: 0.75rem;
            font-weight: 800;
            letter-spacing: 0.06em;
            text-transform: uppercase;
        }
        .stamp-APPROVED { background: #dcfce7; color: #166534; border: 1.5px solid #86efac; }
        .stamp-PENDING  { background: #fef3c7; color: #92400e; border: 1.5px solid #fcd34d; }
        .stamp-REJECTED { background: #fee2e2; color: #991b1b; border: 1.5px solid #fca5a5; }
        .stamp-DRAFT    { background: #f1f5f9; color: #334155; border: 1.5px solid #cbd5e1; }

        @media print {
            body { background: #ffffff !important; }
            .no-print { display: none !important; }
            .report-sheet {
                max-width: none !important;
                margin: 0 !important;
                border: none !important;
                border-radius: 0 !important;
                box-shadow: none !important;
                padding: 0.4cm 0.6cm !important;
            }
            section { page-break-inside: avoid; }
            @page { size: A4; margin: 1.2cm; }
        }
    </style>
</head>
<body>
    <!-- Non-print Floating Action Toolbar -->
    <div class="no-print sticky top-0 z-50 bg-white/95 backdrop-blur border-b border-purple-200 px-6 py-3">
        <div class="max-w-[900px] mx-auto flex flex-wrap items-center justify-between gap-3">
            <div class="flex items-center gap-3">
                <button type="button" onclick="window.history.back()" class="px-3.5 py-2 rounded-lg border border-purple-200 text-gray-700 hover:bg-purple-50 text-sm font-semibold inline-flex items-center gap-2 transition">
                    <i class="fas fa-arrow-left"></i>Back
                </button>
                <span class="text-sm font-bold text-gray-900 hidden sm:inline">Formal Lab Report Preview</span>
            </div>
            <div class="flex items-center gap-2">
                <% if (exp != null) { %>
                <a href="${pageContext.request.contextPath}/experiment/export/<%= HtmlUtil.esc(exp.getExperimentId()) %>"
                   class="px-3.5 py-2 rounded-lg bg-green-50 border border-green-200 text-green-700 hover:bg-green-100 text-sm font-semibold inline-flex items-center gap-2 transition">
                    <i class="fas fa-file-csv"></i>Export CSV
                </a>
                <% } %>
                <button type="button" onclick="window.print()"
                        class="px-5 py-2 rounded-lg bg-purple-700 hover:bg-purple-800 text-white text-sm font-bold shadow inline-flex items-center gap-2 transition">
                    <i class="fas fa-print"></i>Print / Save as PDF
                </button>
            </div>
        </div>
    </div>

    <% if (exp != null) { %>
    <article class="report-sheet">
        <!-- Formal Institutional Header -->
        <header class="flex flex-col sm:flex-row sm:items-start justify-between gap-4 pb-6 mb-6 border-b-2 border-purple-700">
            <div>
                <div class="flex items-center gap-2.5 mb-2">
                    <div class="w-9 h-9 rounded-lg bg-purple-700 text-white flex items-center justify-center font-extrabold text-sm">
                        <i class="fas fa-flask"></i>
                    </div>
                    <div>
                        <p class="text-xs font-extrabold uppercase tracking-widest text-purple-700">OMRS — Optical Materials Research System</p>
                        <p class="text-[11px] text-gray-500">Universiti Malaysia Terengganu • Formal Experiment Laboratory Record</p>
                    </div>
                </div>
                <h1 class="text-2xl font-extrabold text-gray-900 mt-3 leading-snug"><%= HtmlUtil.esc(exp.getTitle()) %></h1>
                <p class="text-xs text-gray-500 mt-1 font-mono">Document ID: <%= HtmlUtil.esc(exp.getExperimentId()) %> • Generated: <%= HtmlUtil.esc(generatedAt) %></p>
            </div>
            <div class="sm:text-right shrink-0">
                <span class="status-stamp stamp-<%= HtmlUtil.esc(status) %>">
                    <i class="fas <%= "APPROVED".equals(status) ? "fa-check-circle" : "PENDING".equals(status) ? "fa-clock" : "REJECTED".equals(status) ? "fa-times-circle" : "fa-pencil-alt" %>"></i>
                    <%= HtmlUtil.esc(status) %>
                </span>
                <p class="text-xs text-gray-600 mt-2"><strong>Study Type:</strong> <%= isComparison ? "Two-Material Comparison" : "Single Material Study" %></p>
                <p class="text-xs text-gray-600"><strong>Experiment Date:</strong> <%= HtmlUtil.esc(expDateStr) %></p>
            </div>
        </header>

        <!-- 1. Researcher & Material Metadata -->
        <section class="mb-7">
            <h2 class="section-heading">1. Experiment &amp; Researcher Information</h2>
            <table class="report-table">
                <tbody>
                    <tr>
                        <th style="width: 24%;">Researcher / Student</th>
                        <td style="width: 26%;"><%= HtmlUtil.esc(exp.getStudentName() != null ? exp.getStudentName() : "N/A") %> (<span class="font-mono text-xs"><%= HtmlUtil.esc(exp.getStudentId()) %></span>)</td>
                        <th style="width: 24%;">Assigned Supervisor</th>
                        <td style="width: 26%;"><%= HtmlUtil.esc(supervisorName) %></td>
                    </tr>
                    <tr>
                        <th>Primary Material (A)</th>
                        <td><strong><%= HtmlUtil.esc(exp.getMaterialType()) %></strong></td>
                        <th>Concentration (A)</th>
                        <td><%= HtmlUtil.esc(exp.getConcentration() != null && !exp.getConcentration().isEmpty() ? exp.getConcentration() : "Not specified") %></td>
                    </tr>
                    <% if (isComparison) { %>
                    <tr>
                        <th>Comparison Material (B)</th>
                        <td><strong><%= HtmlUtil.esc(exp.getMaterialBType() != null ? exp.getMaterialBType() : "Not specified") %></strong></td>
                        <th>Concentration (B)</th>
                        <td><%= HtmlUtil.esc(exp.getMaterialBConcentration() != null ? exp.getMaterialBConcentration() : "Not specified") %></td>
                    </tr>
                    <tr>
                        <th>Comparison Metric</th>
                        <td colspan="3">
                            <%= HtmlUtil.esc(exp.getComparisonMetricLabel() != null ? exp.getComparisonMetricLabel() : "Metric") %>:
                            <strong>Material A = <%= exp.getMaterialAMetricValue() != null ? exp.getMaterialAMetricValue() : "N/A" %></strong> |
                            <strong>Material B = <%= exp.getMaterialBMetricValue() != null ? exp.getMaterialBMetricValue() : "N/A" %></strong>
                        </td>
                    </tr>
                    <% } %>
                    <tr>
                        <th>Replicate Count</th>
                        <td><%= exp.getReplicateCount() != null ? exp.getReplicateCount() : "Not recorded" %></td>
                        <th>Measurement Uncertainty</th>
                        <td><%= HtmlUtil.esc(exp.getMeasurementUncertainty() != null && !exp.getMeasurementUncertainty().isEmpty() ? exp.getMeasurementUncertainty() : "Not recorded") %></td>
                    </tr>
                </tbody>
            </table>
        </section>

        <!-- 2. Objective, Hypothesis & Variables -->
        <section class="mb-7">
            <h2 class="section-heading">2. Research Objective, Hypothesis &amp; Experimental Design</h2>
            <div class="space-y-3 text-sm text-gray-800">
                <div>
                    <p class="font-bold text-gray-900">Study Objective</p>
                    <p class="mt-0.5 whitespace-pre-line"><%= HtmlUtil.esc(exp.getStudyObjective() != null && !exp.getStudyObjective().trim().isEmpty() ? exp.getStudyObjective() : "Not provided.") %></p>
                </div>
                <% if (exp.getHypothesis() != null && !exp.getHypothesis().trim().isEmpty()) { %>
                <div>
                    <p class="font-bold text-gray-900">Hypothesis</p>
                    <p class="mt-0.5 whitespace-pre-line"><%= HtmlUtil.esc(exp.getHypothesis()) %></p>
                </div>
                <% } %>
                <table class="report-table mt-3">
                    <thead>
                        <tr>
                            <th>Independent Variable</th>
                            <th>Dependent Variable</th>
                            <th>Controlled Variables</th>
                        </tr>
                    </thead>
                    <tbody>
                        <tr>
                            <td><%= HtmlUtil.esc(exp.getIndependentVariable() != null && !exp.getIndependentVariable().isEmpty() ? exp.getIndependentVariable() : "—") %></td>
                            <td><%= HtmlUtil.esc(exp.getDependentVariable() != null && !exp.getDependentVariable().isEmpty() ? exp.getDependentVariable() : "—") %></td>
                            <td><%= HtmlUtil.esc(exp.getControlledVariables() != null && !exp.getControlledVariables().isEmpty() ? exp.getControlledVariables() : "—") %></td>
                        </tr>
                    </tbody>
                </table>
            </div>
        </section>

        <!-- 3. Sample Preparation & 3-Sample Comparison Matrix -->
        <section class="mb-7">
            <h2 class="section-heading">3. Preparation Procedure &amp; Sample Matrix</h2>
            <p class="text-sm text-gray-800 whitespace-pre-line mb-4"><%= HtmlUtil.esc(exp.getPreparationNotes() != null && !exp.getPreparationNotes().trim().isEmpty() ? exp.getPreparationNotes() : "No preparation notes recorded.") %></p>
            <table class="report-table">
                <thead>
                    <tr>
                        <th style="width: 22%;">Sample Label</th>
                        <th style="width: 34%;">Experimental Condition</th>
                        <th>Observation / Notes</th>
                    </tr>
                </thead>
                <tbody>
                    <tr>
                        <td class="font-semibold"><%= HtmlUtil.esc(exp.getSampleOneName() != null && !exp.getSampleOneName().isEmpty() ? exp.getSampleOneName() : "Sample 1") %></td>
                        <td><%= HtmlUtil.esc(exp.getSampleOneCondition() != null ? exp.getSampleOneCondition() : "—") %></td>
                        <td><%= HtmlUtil.esc(exp.getSampleOneNotes() != null ? exp.getSampleOneNotes() : "—") %></td>
                    </tr>
                    <tr>
                        <td class="font-semibold"><%= HtmlUtil.esc(exp.getSampleTwoName() != null && !exp.getSampleTwoName().isEmpty() ? exp.getSampleTwoName() : "Sample 2") %></td>
                        <td><%= HtmlUtil.esc(exp.getSampleTwoCondition() != null ? exp.getSampleTwoCondition() : "—") %></td>
                        <td><%= HtmlUtil.esc(exp.getSampleTwoNotes() != null ? exp.getSampleTwoNotes() : "—") %></td>
                    </tr>
                    <tr>
                        <td class="font-semibold"><%= HtmlUtil.esc(exp.getSampleThreeName() != null && !exp.getSampleThreeName().isEmpty() ? exp.getSampleThreeName() : "Sample 3") %></td>
                        <td><%= HtmlUtil.esc(exp.getSampleThreeCondition() != null ? exp.getSampleThreeCondition() : "—") %></td>
                        <td><%= HtmlUtil.esc(exp.getSampleThreeNotes() != null ? exp.getSampleThreeNotes() : "—") %></td>
                    </tr>
                </tbody>
            </table>
        </section>

        <!-- 4. Characterization Methods & Attached Data Files -->
        <section class="mb-7">
            <h2 class="section-heading">4. Characterization Methods &amp; Evidence Files</h2>
            <table class="report-table mb-4">
                <tbody>
                    <tr>
                        <th style="width: 26%;">Methods Used</th>
                        <td><%= HtmlUtil.esc(exp.getCharacterizationMethods() != null && !exp.getCharacterizationMethods().isEmpty() ? exp.getCharacterizationMethods() : "Not specified") %></td>
                    </tr>
                    <tr>
                        <th>Instrument &amp; Scan Range</th>
                        <td>
                            <%= HtmlUtil.esc(exp.getInstrumentDetails() != null && !exp.getInstrumentDetails().isEmpty() ? exp.getInstrumentDetails() : "Standard laboratory instrument") %>
                            <% if (exp.getScanRange() != null && !exp.getScanRange().isEmpty()) { %>
                            • <strong>Scan Range:</strong> <%= HtmlUtil.esc(exp.getScanRange()) %>
                            <% } %>
                        </td>
                    </tr>
                    <% if (exp.getCalibrationReference() != null && !exp.getCalibrationReference().isEmpty()) { %>
                    <tr>
                        <th>Calibration / Baseline</th>
                        <td><%= HtmlUtil.esc(exp.getCalibrationReference()) %></td>
                    </tr>
                    <% } %>
                    <tr>
                        <th>Characterization Notes</th>
                        <td class="whitespace-pre-line"><%= HtmlUtil.esc(exp.getCharacterizationNotes() != null && !exp.getCharacterizationNotes().isEmpty() ? exp.getCharacterizationNotes() : "—") %></td>
                    </tr>
                </tbody>
            </table>

            <% if (testFiles != null && !testFiles.isEmpty()) { %>
            <table class="report-table">
                <thead>
                    <tr>
                        <th>Data ID</th>
                        <th>Test Type</th>
                        <th>File Name</th>
                        <th>Size</th>
                    </tr>
                </thead>
                <tbody>
                    <% for (TestData td : testFiles) { %>
                    <tr>
                        <td class="font-mono text-xs"><%= HtmlUtil.esc(td.getTestDataId()) %></td>
                        <td class="font-semibold"><%= HtmlUtil.esc(td.getTestType()) %></td>
                        <td><%= HtmlUtil.esc(td.getFileName()) %></td>
                        <td class="text-xs"><%= HtmlUtil.esc(td.getFileSize() != null ? td.getFileSize() : "—") %></td>
                    </tr>
                    <% } %>
                </tbody>
            </table>
            <% } %>
        </section>

        <!-- 5. Findings, Conclusions & Next Steps -->
        <section class="mb-7">
            <h2 class="section-heading">5. Conclusions, Limitations &amp; Next Steps</h2>
            <div class="space-y-3 text-sm text-gray-800">
                <% if (isComparison && exp.getComparisonNotes() != null && !exp.getComparisonNotes().trim().isEmpty()) { %>
                <div>
                    <p class="font-bold text-gray-900">Comparison Summary</p>
                    <p class="mt-0.5 whitespace-pre-line"><%= HtmlUtil.esc(exp.getComparisonNotes()) %></p>
                </div>
                <% } %>
                <div>
                    <p class="font-bold text-gray-900">Conclusion</p>
                    <p class="mt-0.5 whitespace-pre-line"><%= HtmlUtil.esc(exp.getConclusion() != null && !exp.getConclusion().trim().isEmpty() ? exp.getConclusion() : "Not recorded.") %></p>
                </div>
                <% if (exp.getLimitations() != null && !exp.getLimitations().trim().isEmpty()) { %>
                <div>
                    <p class="font-bold text-gray-900">Limitations</p>
                    <p class="mt-0.5 whitespace-pre-line"><%= HtmlUtil.esc(exp.getLimitations()) %></p>
                </div>
                <% } %>
                <% if (exp.getNextSteps() != null && !exp.getNextSteps().trim().isEmpty()) { %>
                <div>
                    <p class="font-bold text-gray-900">Recommended Next Steps</p>
                    <p class="mt-0.5 whitespace-pre-line"><%= HtmlUtil.esc(exp.getNextSteps()) %></p>
                </div>
                <% } %>
            </div>
        </section>

        <!-- 6. Supervisor Verification & Feedback -->
        <section class="pt-4 border-t border-gray-200">
            <h2 class="section-heading">6. Supervisor Review &amp; Verification</h2>
            <div class="rounded-xl border border-purple-200 bg-purple-50/40 p-4 text-sm">
                <div class="flex flex-wrap justify-between gap-2 mb-2">
                    <p><strong>Reviewer:</strong> <%= HtmlUtil.esc(supervisorName) %></p>
                    <p><strong>Decision Status:</strong> <span class="font-bold"><%= HtmlUtil.esc(status) %></span></p>
                </div>
                <p class="text-gray-800 whitespace-pre-line">
                    <strong>Supervisor Feedback:</strong>
                    <%= HtmlUtil.esc(exp.getFeedback() != null && !exp.getFeedback().trim().isEmpty() ? exp.getFeedback() : "No review feedback recorded yet.") %>
                </p>
            </div>
            <p class="text-[11px] text-gray-500 mt-5 text-center">
                Generated automatically by OMRS (Optical Materials Research System) • Official Academic Laboratory Record
            </p>
        </section>
    </article>
    <% } %>
</body>
</html>
