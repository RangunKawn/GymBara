<%@page import="java.util.LinkedHashMap"%>
<%@page import="java.util.Map"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.sql.*"%>
<%@page import="com.gymbara.db.DBConnection"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String username = (String) session.getAttribute("user");
    if (username == null) {
        response.sendRedirect("index.jsp");
        return;
    }

    int currentXP = 0;
    int streak = 0;
    ArrayList<String> doneTasks = new ArrayList<String>(); 
    ArrayList<String[]> customTasks = new ArrayList<String[]>(); 

    try {
        Connection con = DBConnection.getConnection();
        
        PreparedStatement ps1 = con.prepareStatement("SELECT total_xp, current_streak FROM users WHERE username=?");
        ps1.setString(1, username);
        ResultSet rs1 = ps1.executeQuery();
        if (rs1.next()) {
            currentXP = rs1.getInt("total_xp");
            streak = rs1.getInt("current_streak");
        }

        PreparedStatement ps2 = con.prepareStatement("SELECT task_name FROM daily_logs WHERE username=? AND log_date=CURRENT_DATE");
        ps2.setString(1, username);
        ResultSet rs2 = ps2.executeQuery();
        while (rs2.next()) doneTasks.add(rs2.getString("task_name"));
        
        PreparedStatement ps3 = con.prepareStatement("SELECT task_name, task_type FROM custom_tasks WHERE username=?");
        ps3.setString(1, username);
        ResultSet rs3 = ps3.executeQuery();
        while (rs3.next()) {
            String tType = rs3.getString("task_type");
            if(tType == null) tType = "Body";
            customTasks.add(new String[]{rs3.getString("task_name"), tType});
        }
        
    } catch (Exception e) { e.printStackTrace(); }

    int xpPerLevel = 500;
    int currentLevel = 1 + (currentXP / xpPerLevel);
    double progressPercent = 0;
    int xpIntoLevel = currentXP % xpPerLevel;
    if (xpPerLevel > 0) {
        progressPercent = ((double)xpIntoLevel / xpPerLevel) * 100;
    }
    int xpNeeded = xpPerLevel - xpIntoLevel;

    String[][] rankData = {
        {"Newbie", "0", "newbie.png"},
        {"Amateur", "1000", "amateur.png"},
        {"Gymrat", "5000", "gymrat.png"},
        {"Pro", "20000", "pro.png"},
        {"Beast", "50000", "beast.png"}
    };

    String currentRankName = "Newbie";
    String currentRankImg = "newbie.png";
    for(String[] r : rankData) {
        if(currentXP >= Integer.parseInt(r[1])) {
            currentRankName = r[0];
            currentRankImg = r[2];
        }
    }

    Map<String, String[][]> workoutFolders = new LinkedHashMap<String, String[][]>();
    workoutFolders.put("Push Day", new String[][]{{"Chest Fly", "50", "3 sets", "Weight"}, {"Dumbell Shoulder Press", "100", "3 sets", "Weight"}, {"Dumbell Lateral Raise", "50", "3 sets", "Weight"}, {"Shoulder Press", "100", "3 sets", "Weight"}, {"Tricep Pushdown", "50", "3 sets", "Weight"}});
    workoutFolders.put("Pull Day", new String[][]{{"Cable Rows", "100", "3 sets", "Weight"}, {"Dumbell Shrug", "50", "3 sets", "Weight"}, {"Face Pulls", "50", "3 sets", "Weight"}, {"Hammer Curl", "50", "3 sets", "Weight"}, {"Preacher Curls", "50", "3 sets", "Weight"}});
    workoutFolders.put("Leg Day", new String[][]{{"Barbell Squat", "100", "3 sets", "Weight"}, {"Goblet Squat", "50", "3 sets", "Weight"}, {"Leg Extension", "50", "3 sets", "Weight"}, {"Leg Press", "100", "3 sets", "Weight"}, {"Seated Calf Raise", "30", "3 sets", "Weight"}});
    workoutFolders.put("Upper Body", new String[][]{{"Dumbell Press", "100", "3 sets", "Weight"}, {"Lat Pulldown", "100", "3 sets", "Weight"}, {"Dips", "50", "3 sets", "Body"}, {"Cable Bent Over Row", "100", "3 sets", "Weight"}, {"Lateral Raise", "50", "3 sets", "Weight"}, {"Barbell Overhead Press", "100", "3 sets", "Weight"}});
    workoutFolders.put("Lower Body", new String[][]{{"Romanian Deadlift", "100", "3 sets", "Weight"}, {"Leg Press", "100", "3 sets", "Weight"}, {"Leg Curl", "50", "3 sets", "Weight"}, {"Calf Raise", "30", "3 sets", "Weight"}});
    workoutFolders.put("Arms", new String[][]{{"Tricep Pushdown", "50", "3 sets", "Weight"}, {"Overhead Tricep Extension", "50", "3 sets", "Weight"}, {"Hammer Curl", "50", "3 sets", "Weight"}, {"Concentration Curl", "50", "3 sets", "Weight"}, {"Barbell Curl", "50", "3 sets", "Weight"}});
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard - Gymbara</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="https://unpkg.com/lucide@latest"></script>
    <script src="https://cdn.jsdelivr.net/npm/canvas-confetti@1.6.0/dist/confetti.browser.min.js"></script>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <script>
        if (localStorage.theme === 'dark' || (!('theme' in localStorage) && window.matchMedia('(prefers-color-scheme: dark)').matches)) {
            document.documentElement.classList.add('dark')
        } else {
            document.documentElement.classList.remove('dark')
        }
        tailwind.config = { darkMode: 'class', theme: { extend: { fontFamily: { sans: ['"Plus Jakarta Sans"', 'sans-serif'] }, colors: { orange: { 50: '#fff7ed', 100: '#ffedd5', 500: '#f97316', 600: '#ea580c' } } } } }
    </script>
    <style>
        ::-webkit-scrollbar { width: 8px; height: 8px; }
        ::-webkit-scrollbar-track { background: transparent; }
        ::-webkit-scrollbar-thumb { background-color: #cbd5e1; border-radius: 20px; border: 3px solid transparent; background-clip: content-box; }
        .dark ::-webkit-scrollbar-thumb { background-color: #475569; }
        ::-webkit-scrollbar-thumb:hover { background-color: #f97316; }

        html { scroll-behavior: smooth; }
        @keyframes popIn { 0% { opacity: 0; transform: scale(0.8); } 100% { opacity: 1; transform: scale(1); } }
        .pop-in { animation: popIn 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275) forwards; }
        @keyframes glow-pulse { 0% { box-shadow: 0 0 0 0 rgba(249, 115, 22, 0.7); border-color: #f97316; } 70% { box-shadow: 0 0 0 10px rgba(249, 115, 22, 0); border-color: #f97316; } 100% { box-shadow: 0 0 0 0 rgba(249, 115, 22, 0); } }
        .glow-effect { animation: glow-pulse 0.6s ease-out; z-index: 10; }
        .sidebar-transition { transition: width 0.3s ease-in-out, padding 0.3s ease-in-out; }
        .fade-text { transition: opacity 0.2s ease-in-out, width 0.2s ease-in-out; white-space: nowrap; overflow: hidden; }
        .progress-bar-transition { transition: width 0.5s cubic-bezier(0.4, 0, 0.2, 1); }
        .tooltip { visibility: hidden; opacity: 0; transition: opacity 0.2s; position: absolute; z-index: 50; width: 220px; bottom: 120%; left: 50%; margin-left: -110px; background-color: #1e293b; color: #fff; text-align: center; border-radius: 8px; padding: 10px; font-size: 12px; font-weight: 500; box-shadow: 0 10px 15px -3px rgba(0, 0, 0, 0.1); }
        .tooltip::after { content: ""; position: absolute; top: 100%; left: 50%; margin-left: -5px; border-width: 5px; border-style: solid; border-color: #1e293b transparent transparent transparent; }
        .has-tooltip:hover .tooltip { visibility: visible; opacity: 1; }
        
        @keyframes slideUp { 0% { transform: translate(-50%, 100%); opacity: 0; } 100% { transform: translate(-50%, 0); opacity: 1; } }
        .toast-enter { animation: slideUp 0.3s cubic-bezier(0.175, 0.885, 0.32, 1.275) forwards; }
    </style>
</head>
<body class="bg-slate-200 dark:bg-slate-900 text-slate-900 dark:text-white font-sans h-screen flex flex-col md:flex-row overflow-hidden transition-colors duration-300">

    <div class="md:hidden flex items-center justify-between p-4 bg-white dark:bg-slate-800 border-b border-gray-200 dark:border-slate-700 z-30">
        <div class="flex items-center gap-2">
             <img src="images/gymbara_logo.png" class="w-8 h-8">
             <span class="font-black text-lg text-slate-900 dark:text-white tracking-tight">GYM<span class="text-orange-500">BARA</span></span>
        </div>
        <div class="flex gap-4 items-center">
            <button onclick="toggleTheme()" class="text-slate-600 dark:text-slate-400"><i data-lucide="moon" class="w-6 h-6 dark:hidden"></i><i data-lucide="sun" class="w-6 h-6 hidden dark:block"></i></button>
            <button onclick="toggleMobileMenu()" class="p-2 text-slate-600 dark:text-slate-400 hover:bg-gray-100 dark:hover:bg-slate-700 rounded-lg transition-colors"><i data-lucide="menu" class="w-6 h-6"></i></button>
        </div>
    </div>
    <div id="mobile-menu" class="fixed inset-0 z-50 bg-white dark:bg-slate-800 transform translate-x-full transition-transform duration-300 md:hidden flex flex-col">
        <div class="p-4 border-b border-gray-100 dark:border-slate-700 flex justify-between items-center bg-white dark:bg-slate-800">
            <span class="font-bold text-lg text-slate-900 dark:text-white">Menu</span>
            <button onclick="toggleMobileMenu()" class="p-2 text-slate-500 dark:text-slate-400 hover:bg-gray-100 dark:hover:bg-slate-700 rounded-lg"><i data-lucide="x" class="w-6 h-6"></i></button>
        </div>
        <nav class="p-4 space-y-2 flex-1 overflow-y-auto">
            <a href="#" onclick="toggleMobileMenu()" class="flex items-center gap-3 px-4 py-4 rounded-xl font-bold bg-orange-50 dark:bg-slate-700 text-orange-700 dark:text-orange-400"><i data-lucide="layout-dashboard" class="w-5 h-5"></i> Dashboard</a>
            <a href="stats.jsp" onclick="toggleMobileMenu()" class="flex items-center gap-3 px-4 py-4 rounded-xl font-medium text-slate-600 dark:text-slate-300 hover:bg-gray-50 dark:hover:bg-slate-700"><i data-lucide="bar-chart-2" class="w-5 h-5"></i> My Stats</a>
            <a href="profile.jsp" onclick="toggleMobileMenu()" class="flex items-center gap-3 px-4 py-4 rounded-xl font-medium text-slate-600 dark:text-slate-300 hover:bg-gray-50 dark:hover:bg-slate-700"><i data-lucide="user" class="w-5 h-5"></i> View Profile</a>
            <hr class="border-gray-100 dark:border-slate-700 my-2">
            <a href="LogoutServlet" class="flex items-center gap-3 px-4 py-4 rounded-xl font-bold text-red-500 hover:bg-red-50 dark:hover:bg-red-900/20"><i data-lucide="log-out" class="w-5 h-5"></i> Logout</a>
        </nav>
    </div>

    <aside id="desktop-sidebar" class="w-64 bg-white dark:bg-slate-800 border-r border-gray-200 dark:border-slate-700 flex-col justify-between hidden md:flex z-20 shadow-xl flex-shrink-0 sidebar-transition relative transition-colors duration-300">
        <button onclick="toggleSidebar()" class="absolute -right-3 top-9 w-6 h-6 bg-white dark:bg-slate-700 border border-gray-200 dark:border-slate-600 rounded-full flex items-center justify-center text-slate-400 dark:text-slate-300 hover:text-orange-500 shadow-sm z-50 transition-colors">
            <i id="sidebar-toggle-icon" data-lucide="chevron-left" class="w-4 h-4 transition-transform duration-300"></i>
        </button>
        <div>
            <div id="sidebar-logo-container" class="pt-8 px-6 flex items-center gap-3 mb-10 overflow-hidden sidebar-transition">
                <div class="w-10 h-10 flex-shrink-0 flex items-center justify-center"><img src="images/gymbara_logo.png" class="w-full h-full object-contain"></div>
                <span id="sidebar-logo-text" class="text-2xl font-black tracking-tight text-slate-900 dark:text-white fade-text">GYM<span class="text-orange-500">BARA</span></span>
            </div>
            <nav class="px-4 space-y-1">
                <a href="#" title="Dashboard" class="group w-full flex items-center gap-3 px-4 py-3.5 rounded-2xl font-bold bg-orange-50 dark:bg-slate-700 text-orange-700 dark:text-orange-400 transition-all overflow-hidden whitespace-nowrap"><i data-lucide="layout-dashboard" class="w-5 h-5 flex-shrink-0"></i> <span class="sidebar-label fade-text">Dashboard</span></a>
                <a href="stats.jsp" title="My Stats" class="group w-full flex items-center gap-3 px-4 py-3.5 rounded-2xl font-medium text-slate-500 dark:text-slate-400 hover:bg-gray-50 dark:hover:bg-slate-700 hover:text-slate-900 dark:hover:text-white transition-all overflow-hidden whitespace-nowrap"><i data-lucide="bar-chart-2" class="w-5 h-5 flex-shrink-0"></i> <span class="sidebar-label fade-text">My Stats</span></a>
                <a href="profile.jsp" title="View Profile" class="group w-full flex items-center gap-3 px-4 py-3.5 rounded-2xl font-medium text-slate-500 dark:text-slate-400 hover:bg-gray-50 dark:hover:bg-slate-700 hover:text-slate-900 dark:hover:text-white transition-all overflow-hidden whitespace-nowrap"><i data-lucide="user" class="w-5 h-5 flex-shrink-0"></i> <span class="sidebar-label fade-text">View Profile</span></a>
            </nav>
        </div>
        <div class="p-4 border-t border-gray-100 dark:border-slate-700 overflow-hidden">
            <a href="LogoutServlet" title="Logout" class="flex items-center gap-3 p-3 rounded-2xl hover:bg-red-50 dark:hover:bg-red-900/20 text-slate-500 dark:text-slate-400 hover:text-red-600 cursor-pointer transition-all"><div class="w-10 h-10 bg-white dark:bg-slate-700 border border-gray-200 dark:border-slate-600 rounded-full flex-shrink-0 flex items-center justify-center overflow-hidden"><i data-lucide="log-out" class="w-5 h-5"></i></div><div class="flex-1 min-w-0 fade-text sidebar-label font-bold">Logout</div></a>
        </div>
    </aside>

    <main class="flex-1 p-6 md:p-10 overflow-y-auto h-screen relative w-full transition-colors duration-300">
        <div class="max-w-6xl mx-auto pb-20">
            
            <section id="dashboard" class="mb-12">
                <header class="flex flex-col md:flex-row md:justify-between md:items-start mb-8 gap-4">
                    <div class="flex-1 w-full md:w-auto">
                        <div class="flex justify-between items-center mb-2">
                            <div>
                                <h1 class="text-3xl md:text-4xl font-black text-slate-900 dark:text-white tracking-tight">Dashboard</h1>
                                <p id="dashboard-level" class="text-slate-500 dark:text-slate-400 mt-1 text-lg">Level <%= currentLevel %></p>
                            </div>
                            <div class="flex items-center gap-4">
                                <button onclick="toggleTheme()" class="p-3 bg-white dark:bg-slate-800 border border-gray-200 dark:border-slate-700 rounded-full text-slate-600 dark:text-slate-300 hover:text-orange-500 dark:hover:text-orange-400 shadow-sm transition-all hidden md:block">
                                    <i data-lucide="moon" class="w-5 h-5 dark:hidden"></i><i data-lucide="sun" class="w-5 h-5 hidden dark:block"></i>
                                </button>
                                <div class="px-5 py-2 bg-white dark:bg-slate-800 border border-gray-200 dark:border-slate-700 rounded-full font-bold text-slate-600 dark:text-slate-300 shadow-sm inline-block flex items-center gap-3">
                                    <div class="flex items-center gap-1 text-orange-600 dark:text-orange-400">
                                        <i data-lucide="flame" class="w-5 h-5 fill-current"></i>
                                        <span id="header-streak" data-val="<%= streak %>">0</span>
                                    </div>
                                    <span class="w-px h-4 bg-gray-200 dark:bg-slate-600"></span>
                                    <span>XP: <span class="text-orange-600 dark:text-orange-400" id="header-xp" data-val="<%= currentXP %>">0</span></span>
                                </div>
                            </div>
                        </div>
                        <div class="relative mt-4">
                            <div class="flex justify-between items-center mb-1">
                                <div class="has-tooltip cursor-help flex items-center gap-1 text-xs text-slate-400 font-bold">
                                    <span>Progress</span><i data-lucide="help-circle" class="w-3 h-3"></i>
                                    <div class="tooltip">You need 500 XP to level up. Maintain a daily streak to earn a +5 XP bonus per task!</div>
                                </div>
                                <p id="dashboard-progress-text" class="text-xs text-right text-slate-400 font-bold tracking-wide"><%= xpNeeded %> XP to next level</p>
                            </div>
                            <div class="w-full bg-gray-200 dark:bg-slate-700 rounded-full h-3 overflow-hidden">
                                <div id="xp-progress-bar" class="bg-orange-500 h-3 rounded-full progress-bar-transition" style="width: <%= progressPercent %>%;"></div>
                            </div>
                        </div>
                    </div>
                </header>
            </section>

            <section id="goals" class="mb-12">
                <div class="flex justify-between items-center mb-6">
                    <h2 class="text-2xl font-bold text-slate-900 dark:text-white">Workout Splits</h2>
                    <button onclick="toggleCreateModal(true)" class="px-5 py-2.5 bg-orange-600 hover:bg-orange-700 text-white rounded-xl font-bold shadow-lg shadow-orange-200 dark:shadow-none transition-all text-sm"><i data-lucide="plus" class="w-4 h-4 inline mr-1"></i> Custom</button>
                </div>
                <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
                    <% for(Map.Entry<String, String[][]> entry : workoutFolders.entrySet()) { String folderName = entry.getKey(); String[][] exercises = entry.getValue(); %>
                    <div class="bg-white dark:bg-slate-800 rounded-3xl border border-gray-200 dark:border-slate-700 shadow-sm overflow-hidden flex flex-col h-full hover:shadow-md transition-all">
                        <div class="p-5 bg-gray-50 dark:bg-slate-700/50 border-b border-gray-100 dark:border-slate-700 flex justify-between items-center">
                            <h3 class="text-xl font-black text-slate-900 dark:text-white"><%= folderName %></h3>
                            <span class="text-xs font-bold bg-white dark:bg-slate-600 px-3 py-1 rounded-full border border-gray-200 dark:border-slate-500 text-slate-500 dark:text-slate-300"><%= exercises.length %> Exercises</span>
                        </div>
                        <div class="p-4 space-y-3 flex-1">
                            <% for(String[] ex : exercises) { 
                                String tName = ex[0]; String tXP = ex[1]; String tDesc = ex[2]; String tType = ex[3]; 
                                String tImgBase = "form_" + tName.toLowerCase().replaceAll("\\s+", ""); 
                                String tIcon = "zap"; if(tType.equals("Weight")) tIcon = "dumbbell"; if(tType.equals("Cardio")) tIcon = "footprints"; boolean isChecked = doneTasks.contains(tName); String circleClass = isChecked ? "bg-orange-500 border-orange-500" : "bg-white dark:bg-slate-700 border-gray-300 dark:border-slate-500"; String iconClass = isChecked ? "opacity-100" : "opacity-0"; String textClass = isChecked ? "text-orange-900 dark:text-orange-400 line-through decoration-orange-300" : "text-slate-700 dark:text-slate-300"; String rowClass = isChecked ? "bg-orange-50/50 dark:bg-orange-900/10" : "hover:bg-gray-50 dark:hover:bg-slate-700"; 
                            %>
                            <label class="group cursor-pointer block" onclick="updateCheckboxVisuals(this)">
                                <input type="checkbox" class="hidden" onchange="toggleTask(this, '<%= tName %>', <%= tXP %>)" <%= isChecked ? "checked" : "" %>>
                                <div class="flex items-center justify-between p-2 rounded-xl transition-all duration-300 <%= rowClass %>" data-role="card">
                                    <div class="flex items-center gap-3">
                                        <div class="w-6 h-6 rounded-full border-2 flex items-center justify-center transition-all duration-300 flex-shrink-0 <%= circleClass %>" data-role="circle"><i data-lucide="check" class="w-3 h-3 text-white transition-opacity <%= iconClass %>" data-role="icon"></i></div>
                                        <div><p class="font-bold text-sm <%= textClass %>" data-role="text"><%= tName %></p><p class="text-[10px] text-slate-400 dark:text-slate-500 font-medium flex items-center gap-1"><%= tDesc %> • <i data-lucide="<%= tIcon %>" class="w-3 h-3"></i></p></div>
                                    </div>
                                    <div class="flex items-center gap-2">
                                        <span class="text-[10px] font-bold text-orange-600 bg-orange-100 dark:bg-orange-900/30 dark:text-orange-400 px-2 py-1 rounded-lg">⚡ <%= tXP %></span>
                                        <button onclick="event.preventDefault(); showFormModal('<%= tImgBase %>', '<%= tName %>')" class="p-1.5 text-slate-300 dark:text-slate-500 hover:text-orange-500 hover:bg-white dark:hover:bg-slate-600 rounded-lg transition-colors"><i data-lucide="eye" class="w-4 h-4"></i></button>
                                    </div>
                                </div>
                            </label>
                            <% } %>
                        </div>
                    </div>
                    <% } %>
                </div>
            </section>

            <% if(customTasks.size() > 0) { %>
            <section class="mb-16">
                <h3 class="text-lg font-bold text-slate-500 dark:text-slate-400 uppercase tracking-wider mb-4 ml-2">Personal Goals (0 XP)</h3>
                <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                    <% for(String[] cTask : customTasks) { String cName = cTask[0]; String cType = cTask[1]; String cIcon = "zap"; if("Weight".equals(cType)) cIcon = "dumbbell"; if("Cardio".equals(cType)) cIcon = "footprints"; boolean isChecked = doneTasks.contains(cName); String circleClass = isChecked ? "bg-orange-500 border-orange-500" : "bg-white dark:bg-slate-700 border-gray-200 dark:border-slate-500"; String iconClass = isChecked ? "opacity-100" : "opacity-0"; String textClass = isChecked ? "text-orange-900 dark:text-orange-400 line-through decoration-orange-300" : "text-slate-900 dark:text-white"; String cardBgClass = isChecked ? "bg-orange-50 dark:bg-orange-900/20 border-orange-200 dark:border-orange-900" : "bg-white dark:bg-slate-800 border-gray-100 dark:border-slate-700"; %>
                    <label class="group block cursor-pointer relative" onclick="updateCheckboxVisuals(this)">
                        <input type="checkbox" class="hidden" onchange="toggleTask(this, '<%= cName %>', 0)" <%= isChecked ? "checked" : "" %>>
                        <div class="p-4 rounded-2xl border shadow-sm flex items-center justify-between transition-all hover:shadow-md <%= cardBgClass %>" data-role="card">
                            <div class="flex items-center gap-4">
                                <div class="w-8 h-8 rounded-full border-2 flex items-center justify-center transition-all duration-300 <%= circleClass %>" data-role="circle"><i data-lucide="check" class="w-4 h-4 text-white transition-opacity <%= iconClass %>" data-role="icon"></i></div>
                                <div><h3 class="font-bold text-md <%= textClass %>" data-role="text"><%= cName %></h3><span class="text-[10px] text-slate-400 dark:text-slate-500 flex items-center gap-1 font-bold uppercase tracking-wide"><i data-lucide="<%= cIcon %>" class="w-3 h-3"></i> <%= cType %></span></div>
                            </div>
                            <button onclick="event.preventDefault(); deleteCustomTask('<%= cName %>')" class="p-2 text-slate-300 dark:text-slate-500 hover:text-red-500 hover:bg-red-50 dark:hover:bg-red-900/20 rounded-full transition-colors"><i data-lucide="trash-2" class="w-4 h-4"></i></button>
                        </div>
                    </label>
                    <% } %>
                </div>
            </section>
            <% } %>

            <section id="ranks" class="mb-12">
                <div class="flex justify-between items-end mb-6">
                    <div class="has-tooltip relative cursor-help">
                        <h2 class="text-2xl font-bold text-slate-900 dark:text-white flex items-center gap-2">Rank Ladder <i data-lucide="help-circle" class="w-5 h-5 text-slate-400"></i></h2>
                        <div class="tooltip left-0 ml-0 bottom-full mb-2">Unlock new ranks by gaining total XP. Each rank requires significantly more effort!</div>
                        <p class="text-slate-500 dark:text-slate-400 text-sm mt-1">Climb the ranks by earning XP.</p>
                    </div>
                    <div class="flex gap-2">
                        <button type="button" onclick="scrollRanks('left')" class="p-2.5 rounded-full bg-white dark:bg-slate-800 border border-gray-200 dark:border-slate-700 hover:bg-gray-50 dark:hover:bg-slate-700 text-slate-400 dark:text-slate-500 hover:text-slate-900 dark:hover:text-white hover:shadow-md transition-all active:scale-95"><i data-lucide="chevron-left" class="w-5 h-5"></i></button>
                        <button type="button" onclick="scrollRanks('right')" class="p-2.5 rounded-full bg-white dark:bg-slate-800 border border-gray-200 dark:border-slate-700 hover:bg-gray-50 dark:hover:bg-slate-700 text-slate-400 dark:text-slate-500 hover:text-slate-900 dark:hover:text-white hover:shadow-md transition-all active:scale-95"><i data-lucide="chevron-right" class="w-5 h-5"></i></button>
                    </div>
                </div>
                <div id="ranks-container" class="flex flex-nowrap gap-5 overflow-x-auto p-8 snap-x snap-mandatory hide-scrollbar -mx-8 px-8 scroll-smooth">
                    <% for(int i=0; i<rankData.length; i++) {
                        String rName = rankData[i][0]; int rMinXP = Integer.parseInt(rankData[i][1]); String rImg = rankData[i][2];
                        String state = (currentXP >= rMinXP) ? "completed" : "locked";
                        boolean isCurrent = (currentXP >= rMinXP && (i == rankData.length - 1 || currentXP < Integer.parseInt(rankData[i+1][1])));
                        if(isCurrent) state = "current";
                        
                        String gradient = "bg-white dark:bg-slate-800"; 
                        if(rName.equals("Newbie")) gradient = "bg-gradient-to-br from-slate-50 to-gray-100 dark:from-slate-800 dark:to-slate-700";
                        else if(rName.equals("Amateur")) gradient = "bg-gradient-to-br from-orange-50 to-amber-100 dark:from-orange-950/30 dark:to-amber-900/30";
                        else if(rName.equals("Gymrat")) gradient = "bg-gradient-to-br from-cyan-50 to-blue-100 dark:from-cyan-950/30 dark:to-blue-900/30";
                        else if(rName.equals("Pro")) gradient = "bg-gradient-to-br from-slate-100 to-slate-200 dark:from-slate-700 dark:to-slate-600 border-2 border-slate-300 dark:border-slate-500";
                        else if(rName.equals("Beast")) gradient = "bg-gradient-to-br from-yellow-50 to-yellow-100 dark:from-yellow-950/30 dark:to-yellow-900/30 border-2 border-yellow-300 dark:border-yellow-600";

                        String cardClass = gradient + " border-gray-100 dark:border-slate-700 opacity-60 grayscale";
                        String btnClass = "bg-gray-100 dark:bg-slate-700 text-gray-400 dark:text-slate-500";
                        String btnText = "Locked";
                        if ("completed".equals(state)) { cardClass = gradient + " border-green-200 dark:border-green-900 border-2"; btnClass = "bg-green-100 dark:bg-green-900/30 text-green-700 dark:text-green-400"; btnText = "Completed"; }
                        else if ("current".equals(state)) { cardClass = gradient + " border-orange-500 border-4 shadow-2xl shadow-orange-200/50 dark:shadow-none scale-105 z-10 ring-4 ring-orange-100 dark:ring-orange-900/50"; btnClass = "bg-orange-600 text-white shadow-lg shadow-orange-200 dark:shadow-none"; btnText = "Current Rank"; }
                    %>
                    <div class="min-w-[280px] snap-center flex-shrink-0 relative">
                        <div class="h-full rounded-[2rem] p-6 flex flex-col justify-between <%= cardClass %> transition-all duration-300">
                            <div class="flex justify-end items-start">
                                <% if("completed".equals(state)) { %><div class="w-8 h-8 rounded-full bg-green-100 dark:bg-green-900/30 flex items-center justify-center"><i data-lucide="check" class="w-4 h-4 text-green-600 dark:text-green-400"></i></div><% } %>
                                <% if("locked".equals(state)) { %><div class="w-8 h-8 rounded-full bg-slate-50 dark:bg-slate-700 flex items-center justify-center"><i data-lucide="lock" class="w-4 h-4 text-slate-300 dark:text-slate-500"></i></div><% } %>
                            </div>
                            <div class="flex flex-col items-center my-6">
                                <h3 class="text-xl font-black text-slate-900 dark:text-white mb-1"><%= rName %></h3>
                                <p class="text-xs font-bold text-slate-400 dark:text-slate-500 uppercase tracking-wider mb-4">Lvl <%= i*10 %>+</p>
                                <img src="images/<%= rImg %>" alt="<%= rName %>" class="w-32 h-32 object-contain drop-shadow-md">
                            </div>
                            <div class="mt-2 text-center"><span class="px-6 py-3 rounded-xl font-bold text-sm tracking-wide <%= btnClass %> inline-block w-full"><%= btnText %></span></div>
                        </div>
                    </div>
                    <% } %>
                </div>
            </section>
            <div class="flex justify-center mt-10 pb-10"></div>
        </div>
    </main>

    <div id="toast" class="fixed bottom-10 left-1/2 -translate-x-1/2 bg-slate-900 dark:bg-white text-white dark:text-slate-900 px-6 py-3 rounded-2xl shadow-2xl font-bold flex items-center gap-3 z-50 opacity-0 pointer-events-none transition-all duration-300 scale-95" style="z-index: 9999;">
        <div class="bg-green-500 rounded-full p-1"><i data-lucide="check" class="w-3 h-3 text-white"></i></div>
        <span id="toast-message">Task Complete!</span>
    </div>

    <div id="delete-modal" class="fixed inset-0 bg-slate-900/40 backdrop-blur-sm z-50 hidden flex items-center justify-center p-6"><div class="bg-white dark:bg-slate-800 rounded-[2rem] p-8 max-w-sm w-full shadow-2xl relative text-center"><div class="w-16 h-16 bg-red-100 dark:bg-red-900/30 rounded-full flex items-center justify-center mx-auto mb-4 text-red-500"><i data-lucide="alert-triangle" class="w-8 h-8"></i></div><h2 class="text-2xl font-black text-slate-900 dark:text-white mb-2">Delete Goal?</h2><p class="text-slate-500 dark:text-slate-400 text-sm mb-6">Are you sure you want to delete <span id="delete-target-name" class="font-bold text-slate-900 dark:text-white"></span>? This action cannot be undone.</p><div class="flex gap-3"><button onclick="closeDeleteModal()" class="flex-1 py-3 bg-gray-100 dark:bg-slate-700 hover:bg-gray-200 dark:hover:bg-slate-600 text-slate-600 dark:text-white font-bold rounded-xl transition-colors">Cancel</button><button onclick="confirmDelete()" class="flex-1 py-3 bg-red-500 hover:bg-red-600 text-white font-bold rounded-xl shadow-lg shadow-red-200 dark:shadow-none transition-colors">Delete</button></div></div></div>
    <form id="delete-form" action="CustomTaskServlet" method="POST" class="hidden"><input type="hidden" name="action" value="delete"><input type="hidden" name="taskName" id="delete-task-name"></form>
    <div id="level-modal" class="fixed inset-0 bg-slate-900/80 backdrop-blur-sm z-50 hidden flex items-center justify-center p-6"><div class="bg-white dark:bg-slate-800 rounded-[2rem] p-8 max-w-sm w-full shadow-2xl relative text-center pop-in"><div class="w-20 h-20 bg-orange-100 dark:bg-orange-900/20 rounded-full flex items-center justify-center mx-auto mb-4 text-4xl">🎉</div><h2 class="text-3xl font-black text-slate-900 dark:text-white mb-2">Level Up!</h2><p class="text-slate-500 dark:text-slate-400 mb-6">You are now <strong class="text-orange-600 dark:text-orange-400">Level <span id="new-level-num"></span></strong></p><button onclick="closeLevelModal()" class="w-full py-3 bg-orange-600 text-white font-bold rounded-xl shadow-lg">Keep Grinding</button></div></div>
    <div id="rank-modal" class="fixed inset-0 bg-slate-900/90 backdrop-blur-md z-50 hidden flex items-center justify-center p-6"><div class="bg-gradient-to-b from-yellow-50 to-white dark:from-slate-800 dark:to-slate-900 rounded-[2rem] p-10 max-w-sm w-full shadow-2xl relative text-center pop-in border-4 border-yellow-200 dark:border-yellow-900"><div class="absolute -top-10 left-1/2 transform -translate-x-1/2 w-24 h-24 bg-yellow-400 dark:bg-yellow-600 rounded-full flex items-center justify-center shadow-lg border-4 border-white dark:border-slate-800 text-5xl">👑</div><div class="mt-10"><h2 class="text-3xl font-black text-slate-900 dark:text-white mb-2">Rank Up!</h2><p class="text-slate-500 dark:text-slate-400 text-sm font-bold uppercase tracking-wider mb-6">New Rank Unlocked</p><img id="new-rank-img" src="" class="w-32 h-32 mx-auto object-contain mb-4 drop-shadow-xl animate-bounce"><h3 class="text-2xl font-black text-yellow-600 dark:text-yellow-400 mb-6" id="new-rank-name"></h3><button onclick="closeRankModal()" class="w-full py-3 bg-yellow-500 hover:bg-yellow-600 text-white font-bold rounded-xl shadow-lg">Awesome!</button></div></div></div>
    <div id="form-modal" class="fixed inset-0 bg-slate-900/80 backdrop-blur-sm z-50 hidden flex items-center justify-center p-6 opacity-0 transition-opacity duration-300"><div class="bg-white dark:bg-slate-800 rounded-[2rem] p-6 max-w-2xl w-full shadow-2xl transform scale-95 transition-transform duration-300 relative" id="form-modal-card"><div class="flex justify-between items-center mb-4"><h3 class="text-2xl font-black text-slate-900 dark:text-white" id="form-title">Proper Form</h3><button onclick="closeFormModal()" class="p-2 bg-gray-100 dark:bg-slate-700 hover:bg-gray-200 dark:hover:bg-slate-600 rounded-full text-slate-500 dark:text-slate-400 transition-colors"><i data-lucide="x" class="w-5 h-5"></i></button></div><div class="bg-gray-100 dark:bg-slate-900 rounded-2xl overflow-hidden flex items-center justify-center"><img id="form-image" src="" alt="Exercise Form" class="w-full h-auto max-h-[60vh] object-contain"></div></div></div>
    <div id="create-modal" class="fixed inset-0 bg-slate-900/40 backdrop-blur-sm z-50 hidden flex items-center justify-center p-6"><div class="bg-white dark:bg-slate-800 rounded-[2rem] p-8 max-w-sm w-full shadow-2xl relative"><h2 class="text-2xl font-black text-slate-900 dark:text-white mb-2">Create Custom Goal</h2><p class="text-slate-500 dark:text-slate-400 text-sm mb-6">Add your own personal exercise. (0 XP)</p><form action="CustomTaskServlet" method="POST" class="space-y-4"><input type="hidden" name="action" value="add"><div><label class="block text-xs font-bold text-slate-400 uppercase tracking-wider mb-2 ml-1">Goal Name</label><input type="text" name="taskName" placeholder="e.g. Swimming" required class="w-full px-4 py-3 bg-gray-50 dark:bg-slate-700 border border-gray-200 dark:border-slate-600 rounded-xl font-bold text-slate-900 dark:text-white focus:border-orange-500 outline-none"></div><div><label class="block text-xs font-bold text-slate-400 uppercase tracking-wider mb-2 ml-1">Type</label><div class="grid grid-cols-3 gap-2"><label class="cursor-pointer"><input type="radio" name="taskType" value="Weight" class="peer hidden"><div class="py-3 bg-gray-50 dark:bg-slate-700 border border-gray-200 dark:border-slate-600 rounded-xl text-center peer-checked:bg-orange-50 dark:peer-checked:bg-orange-900/20 peer-checked:border-orange-500 dark:peer-checked:border-orange-500 peer-checked:text-orange-600 dark:peer-checked:text-orange-400 hover:bg-gray-100 dark:hover:bg-slate-600 transition-all text-slate-700 dark:text-slate-300"><i data-lucide="dumbbell" class="w-5 h-5 mx-auto mb-1"></i><span class="text-xs font-bold">Weight</span></div></label><label class="cursor-pointer"><input type="radio" name="taskType" value="Cardio" class="peer hidden"><div class="py-3 bg-gray-50 dark:bg-slate-700 border border-gray-200 dark:border-slate-600 rounded-xl text-center peer-checked:bg-orange-50 dark:peer-checked:bg-orange-900/20 peer-checked:border-orange-500 dark:peer-checked:border-orange-500 peer-checked:text-orange-600 dark:peer-checked:text-orange-400 hover:bg-gray-100 dark:hover:bg-slate-600 transition-all text-slate-700 dark:text-slate-300"><i data-lucide="footprints" class="w-5 h-5 mx-auto mb-1"></i><span class="text-xs font-bold">Cardio</span></div></label><label class="cursor-pointer"><input type="radio" name="taskType" value="Body" class="peer hidden" checked><div class="py-3 bg-gray-50 dark:bg-slate-700 border border-gray-200 dark:border-slate-600 rounded-xl text-center peer-checked:bg-orange-50 dark:peer-checked:bg-orange-900/20 peer-checked:border-orange-500 dark:peer-checked:border-orange-500 peer-checked:text-orange-600 dark:peer-checked:text-orange-400 hover:bg-gray-100 dark:hover:bg-slate-600 transition-all text-slate-700 dark:text-slate-300"><i data-lucide="zap" class="w-5 h-5 mx-auto mb-1"></i><span class="text-xs font-bold">Body</span></div></label></div></div><div class="flex gap-3 mt-4"><button type="button" onclick="toggleCreateModal(false)" class="flex-1 py-3 bg-gray-100 dark:bg-slate-700 hover:bg-gray-200 dark:hover:bg-slate-600 text-slate-600 dark:text-white font-bold rounded-xl">Cancel</button><button type="submit" class="flex-1 py-3 bg-orange-600 hover:bg-orange-700 text-white font-bold rounded-xl shadow-lg shadow-orange-200 dark:shadow-none">Add Goal</button></div></form></div></div>

    <script>
        lucide.createIcons();

        function animateValue(id, start, end, duration) {
            if (start === end) return;
            const obj = document.getElementById(id);
            const range = end - start;
            const minTimer = 50;
            let stepTime = Math.abs(Math.floor(duration / range));
            stepTime = Math.max(stepTime, minTimer);
            let startTime = new Date().getTime();
            let endTime = startTime + duration;
            let timer;
            function run() {
                let now = new Date().getTime();
                let remaining = Math.max((endTime - now) / duration, 0);
                let value = Math.round(end - (remaining * range));
                obj.innerHTML = value;
                if (value == end) clearInterval(timer);
            }
            timer = setInterval(run, stepTime);
            run();
        }

        window.onload = function() {
            const xpEl = document.getElementById("header-xp");
            const streakEl = document.getElementById("header-streak");
            animateValue("header-xp", 0, parseInt(xpEl.getAttribute("data-val")), 1500);
            animateValue("header-streak", 0, parseInt(streakEl.getAttribute("data-val")), 1500);
        };

        function toggleTheme() {
            if (document.documentElement.classList.contains('dark')) {
                document.documentElement.classList.remove('dark'); localStorage.theme = 'light';
            } else {
                document.documentElement.classList.add('dark'); localStorage.theme = 'dark';
            }
        }

        function toggleMobileMenu() {
            const menu = document.getElementById('mobile-menu');
            if (menu.classList.contains('translate-x-full')) { menu.classList.remove('translate-x-full'); menu.classList.add('translate-x-0'); }
            else { menu.classList.add('translate-x-full'); menu.classList.remove('translate-x-0'); }
        }

        let isSidebarCollapsed = false;
        function toggleSidebar() {
            const sidebar = document.getElementById('desktop-sidebar');
            const logoText = document.getElementById('sidebar-logo-text');
            const logoContainer = document.getElementById('sidebar-logo-container');
            const labels = document.querySelectorAll('.sidebar-label');
            const icon = document.getElementById('sidebar-toggle-icon');

            if (isSidebarCollapsed) {
                sidebar.classList.remove('w-20'); sidebar.classList.add('w-64');
                logoContainer.classList.add('px-6', 'gap-3'); logoContainer.classList.remove('justify-center', 'px-0');
                logoText.classList.remove('w-0', 'opacity-0');
                labels.forEach(l => l.classList.remove('w-0', 'opacity-0'));
                icon.classList.remove('rotate-180');
                isSidebarCollapsed = false;
            } else {
                sidebar.classList.remove('w-64'); sidebar.classList.add('w-20');
                logoContainer.classList.remove('px-6', 'gap-3'); logoContainer.classList.add('justify-center', 'px-0');
                logoText.classList.add('w-0', 'opacity-0');
                labels.forEach(l => l.classList.add('w-0', 'opacity-0'));
                icon.classList.add('rotate-180');
                isSidebarCollapsed = true;
            }
        }

        function scrollRanks(direction) {
            const container = document.getElementById('ranks-container');
            const scrollAmount = 300; 
            if (direction === 'left') container.scrollLeft -= scrollAmount;
            else container.scrollLeft += scrollAmount;
        }

        function updateCheckboxVisuals(label) {
            const checkbox = label.querySelector('input[type="checkbox"]');
            const circle = label.querySelector('[data-role="circle"]');
            const icon = label.querySelector('[data-role="icon"]');
            const text = label.querySelector('[data-role="text"]');
            const row = label.querySelector('[data-role="card"]');
            
            setTimeout(() => {
                if (checkbox.checked) {
                    circle.classList.remove('bg-white', 'dark:bg-slate-700', 'border-gray-300', 'dark:border-slate-500');
                    circle.classList.add('bg-orange-500', 'border-orange-500');
                    icon.classList.remove('opacity-0'); icon.classList.add('opacity-100');
                    text.classList.remove('text-slate-700', 'dark:text-slate-300'); text.classList.add('text-orange-900', 'dark:text-orange-400', 'line-through', 'decoration-orange-300');
                    row.classList.remove('hover:bg-gray-50', 'dark:hover:bg-slate-700');
                    row.classList.add('bg-orange-50/50', 'dark:bg-orange-900/10');
                    row.classList.add('glow-effect'); setTimeout(() => row.classList.remove('glow-effect'), 600);
                } else {
                    circle.classList.add('bg-white', 'dark:bg-slate-700', 'border-gray-300', 'dark:border-slate-500');
                    circle.classList.remove('bg-orange-500', 'border-orange-500');
                    icon.classList.add('opacity-0'); icon.classList.remove('opacity-100');
                    text.classList.add('text-slate-700', 'dark:text-slate-300'); text.classList.remove('text-orange-900', 'dark:text-orange-400', 'line-through', 'decoration-orange-300');
                    row.classList.add('hover:bg-gray-50', 'dark:hover:bg-slate-700');
                    row.classList.remove('bg-orange-50/50', 'dark:bg-orange-900/10');
                }
            }, 10);
        }

        function showToast(message) {
            const toast = document.getElementById("toast");
            const msg = document.getElementById("toast-message");
            msg.innerText = message;
            toast.classList.remove("opacity-0", "pointer-events-none", "scale-95");
            toast.classList.add("toast-enter", "scale-100");
            setTimeout(() => {
                toast.classList.add("opacity-0", "pointer-events-none", "scale-95");
                toast.classList.remove("toast-enter", "scale-100");
            }, 3000);
        }

        function toggleTask(checkbox, taskName, xp) {
            const xpSpan = document.getElementById("header-xp");
            const bar = document.getElementById("xp-progress-bar");
            const levelText = document.getElementById("dashboard-level");
            const progressText = document.getElementById("dashboard-progress-text");
            
            let currentVal = parseInt(xpSpan.innerText);
            let streakCount = parseInt(document.getElementById("header-streak").innerText);
            let bonus = streakCount * 5;
            let totalIncrement = xp + bonus; 
            
            let newVal = checkbox.checked ? currentVal + totalIncrement : currentVal - totalIncrement;
            
            if (checkbox.checked) {
                if (bonus > 0) {
                    showToast("Nice! " + xp + " XP + " + bonus + " Streak Bonus");
                } else {
                    showToast("Task Complete! +" + xp + " XP");
                }
                animateValue("header-xp", currentVal, newVal, 500);
            } else {
                xpSpan.innerText = newVal;
            }
            
            const action = checkbox.checked ? "check" : "uncheck";
            const xhr = new XMLHttpRequest();
            xhr.open("POST", "TaskServlet", true);
            xhr.setRequestHeader("Content-Type", "application/x-www-form-urlencoded");
            xhr.onreadystatechange = function() {
                if (this.readyState === 4 && this.status === 200) {
                    const data = JSON.parse(this.responseText);
                    document.getElementById("header-xp").innerText = data.xp;
                    document.getElementById("header-streak").innerText = data.streak;
                    const newLevel = Math.floor(data.xp / 500) + 1;
                    const newProgress = (data.xp % 500) / 500 * 100;
                    const needed = 500 - (data.xp % 500);
                    levelText.innerText = "Level " + newLevel;
                    progressText.innerText = needed + " XP to next level";
                    bar.style.width = newProgress + "%";
                    if (data.levelUp) {
                        launchConfetti();
                        document.getElementById("new-level-num").innerText = data.newLevel;
                        document.getElementById("level-modal").classList.remove("hidden");
                    }
                    if (data.rankUp) {
                        launchConfetti();
                        document.getElementById("new-rank-name").innerText = data.newRank;
                        document.getElementById("new-rank-img").src = "images/" + data.rankImg;
                        document.getElementById("rank-modal").classList.remove("hidden");
                    }
                }
            };
            xhr.send("taskName=" + encodeURIComponent(taskName) + "&xp=" + xp + "&action=" + action);
        }

        function launchConfetti() { confetti({ particleCount: 150, spread: 70, origin: { y: 0.6 } }); }
        function closeLevelModal() { document.getElementById("level-modal").classList.add("hidden"); }
        function closeRankModal() { document.getElementById("rank-modal").classList.add("hidden"); location.reload(); }
        
        const formModal = document.getElementById('form-modal');
        const formModalCard = document.getElementById('form-modal-card');
        const formImage = document.getElementById('form-image');
        const formTitle = document.getElementById('form-title');
        
        function showFormModal(imgBase, taskName) { 
            formImage.src = "images/" + imgBase + ".jpg";
            formImage.onerror = function() {
                this.src = "images/" + imgBase + ".png";
                this.onerror = null;
            };
            formTitle.innerText = taskName + " Form"; 
            formModal.classList.remove('hidden'); 
            setTimeout(() => { formModal.classList.remove('opacity-0'); formModalCard.classList.remove('scale-95'); formModalCard.classList.add('scale-100'); }, 10); 
        }
        function closeFormModal() { formModal.classList.add('opacity-0'); formModalCard.classList.remove('scale-100'); formModalCard.classList.add('scale-100'); setTimeout(() => { formModal.classList.add('hidden'); formImage.src = ""; }, 300); }
        function toggleCreateModal(show) { const modal = document.getElementById('create-modal'); if(show) modal.classList.remove('hidden'); else modal.classList.add('hidden'); }
        let taskToDelete = "";
        function deleteCustomTask(taskName) { taskToDelete = taskName; document.getElementById('delete-target-name').innerText = '"' + taskName + '"'; document.getElementById('delete-modal').classList.remove('hidden'); }
        function closeDeleteModal() { document.getElementById('delete-modal').classList.add('hidden'); }
        function confirmDelete() { document.getElementById('delete-task-name').value = taskToDelete; document.getElementById('delete-form').submit(); }
    </script>
</body>
</html>