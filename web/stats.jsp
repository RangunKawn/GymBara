<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.*"%>
<%@page import="java.sql.*"%>
<%@page import="com.gymbara.db.DBConnection"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String username = (String) session.getAttribute("user");
    if (username == null) {
        response.sendRedirect("index.jsp");
        return;
    }

    String chartLabels = "";
    String chartData = "";
    int totalWeeklyXP = 0;
    int maxDailyXP = 0;

    try {
        Connection con = DBConnection.getConnection();
        Map<String, Integer> xpMap = new LinkedHashMap<String, Integer>();
        SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
        SimpleDateFormat labelFormat = new SimpleDateFormat("EEE"); 
        
        Calendar cal = Calendar.getInstance();
        cal.add(Calendar.DAY_OF_YEAR, -6);
        
        for(int i=0; i<7; i++) {
            xpMap.put(sdf.format(cal.getTime()), 0);
            cal.add(Calendar.DAY_OF_YEAR, 1);
        }

        String sql = "SELECT log_date, SUM(xp_gained) as daily_total FROM daily_logs WHERE username=? AND log_date >= ? GROUP BY log_date";
        PreparedStatement ps = con.prepareStatement(sql);
        ps.setString(1, username);
        cal = Calendar.getInstance();
        cal.add(Calendar.DAY_OF_YEAR, -6);
        ps.setDate(2, new java.sql.Date(cal.getTimeInMillis()));
        
        ResultSet rs = ps.executeQuery();
        while(rs.next()) {
            String dbDate = rs.getString("log_date");
            int dailyTotal = rs.getInt("daily_total");
            if(xpMap.containsKey(dbDate)) {
                xpMap.put(dbDate, dailyTotal);
                if (dailyTotal > maxDailyXP) maxDailyXP = dailyTotal;
            }
        }

        StringBuilder labelsBuilder = new StringBuilder();
        StringBuilder dataBuilder = new StringBuilder();
        
        for (Map.Entry<String, Integer> entry : xpMap.entrySet()) {
            java.util.Date d = sdf.parse(entry.getKey());
            labelsBuilder.append("'").append(labelFormat.format(d)).append("',");
            dataBuilder.append(entry.getValue()).append(",");
            totalWeeklyXP += entry.getValue();
        }
        
        if (labelsBuilder.length() > 0) labelsBuilder.setLength(labelsBuilder.length() - 1);
        if (dataBuilder.length() > 0) dataBuilder.setLength(dataBuilder.length() - 1);
        
        chartLabels = labelsBuilder.toString();
        chartData = dataBuilder.toString();
        
    } catch(Exception e) { e.printStackTrace(); }

    int suggestedMax = (maxDailyXP < 200) ? 200 : maxDailyXP + 50;
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Stats - Gymbara</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="https://unpkg.com/lucide@latest"></script>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <script>
        if (localStorage.theme === 'dark' || (!('theme' in localStorage) && window.matchMedia('(prefers-color-scheme: dark)').matches)) {
            document.documentElement.classList.add('dark')
        } else {
            document.documentElement.classList.remove('dark')
        }

        tailwind.config = {
            darkMode: 'class',
            theme: {
                extend: {
                    fontFamily: { sans: ['"Plus Jakarta Sans"', 'sans-serif'] },
                    colors: { orange: { 50: '#fff7ed', 100: '#ffedd5', 200: '#fed7aa', 500: '#f97316', 600: '#ea580c' } }
                }
            }
        }
    </script>
    <style>
        .sidebar-transition { transition: width 0.3s ease-in-out, padding 0.3s ease-in-out; }
        .fade-text { transition: opacity 0.2s ease-in-out, width 0.2s ease-in-out; white-space: nowrap; overflow: hidden; }
        .hide-scrollbar::-webkit-scrollbar { display: none; }
        .hide-scrollbar { -ms-overflow-style: none; scrollbar-width: none; }
    </style>
</head>
<body class="bg-slate-200 dark:bg-slate-900 text-slate-900 dark:text-white font-sans h-screen flex flex-col md:flex-row overflow-hidden transition-colors duration-300">

    <div class="md:hidden flex items-center justify-between p-4 bg-white dark:bg-slate-800 border-b border-gray-200 dark:border-slate-700 z-30">
        <div class="flex items-center gap-2">
             <img src="images/gymbara_logo.png" class="w-8 h-8">
             <span class="font-black text-lg text-slate-900 dark:text-white tracking-tight">GYM<span class="text-orange-500">BARA</span></span>
        </div>
        <div class="flex gap-4 items-center">
            <button onclick="toggleTheme()" class="text-slate-600 dark:text-slate-400">
                <i data-lucide="moon" class="w-6 h-6 dark:hidden"></i>
                <i data-lucide="sun" class="w-6 h-6 hidden dark:block"></i>
            </button>
            <button onclick="toggleMobileMenu()" class="p-2 text-slate-600 dark:text-slate-400 hover:bg-gray-100 dark:hover:bg-slate-700 rounded-lg transition-colors"><i data-lucide="menu" class="w-6 h-6"></i></button>
        </div>
    </div>

    <div id="mobile-menu" class="fixed inset-0 z-50 bg-white dark:bg-slate-800 transform translate-x-full transition-transform duration-300 md:hidden flex flex-col">
        <div class="p-4 border-b border-gray-100 dark:border-slate-700 flex justify-between items-center bg-white dark:bg-slate-800">
            <span class="font-bold text-lg text-slate-900 dark:text-white">Menu</span>
            <button onclick="toggleMobileMenu()" class="p-2 text-slate-500 dark:text-slate-400 hover:bg-gray-100 dark:hover:bg-slate-700 rounded-lg"><i data-lucide="x" class="w-6 h-6"></i></button>
        </div>
        <nav class="p-4 space-y-2 flex-1 overflow-y-auto">
            <a href="dashboard.jsp" class="flex items-center gap-3 px-4 py-4 rounded-xl font-medium text-slate-600 dark:text-slate-300 hover:bg-gray-50 dark:hover:bg-slate-700">
                <i data-lucide="layout-dashboard" class="w-5 h-5"></i> Dashboard
            </a>
            <a href="#" class="flex items-center gap-3 px-4 py-4 rounded-xl font-bold bg-orange-50 dark:bg-slate-700 text-orange-700 dark:text-orange-400">
                <i data-lucide="bar-chart-2" class="w-5 h-5"></i> My Stats
            </a>
            <a href="profile.jsp" class="flex items-center gap-3 px-4 py-4 rounded-xl font-medium text-slate-600 dark:text-slate-300 hover:bg-gray-50 dark:hover:bg-slate-700">
                <i data-lucide="user" class="w-5 h-5"></i> View Profile
            </a>
            <hr class="border-gray-100 dark:border-slate-700 my-2">
            <a href="LogoutServlet" class="flex items-center gap-3 px-4 py-4 rounded-xl font-bold text-red-500 hover:bg-red-50 dark:hover:bg-red-900/20">
                <i data-lucide="log-out" class="w-5 h-5"></i> Logout
            </a>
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
                <a href="dashboard.jsp" title="Dashboard" class="group w-full flex items-center gap-3 px-4 py-3.5 rounded-2xl font-medium text-slate-500 dark:text-slate-400 hover:bg-gray-50 dark:hover:bg-slate-700 hover:text-slate-900 dark:hover:text-white transition-all overflow-hidden whitespace-nowrap">
                    <i data-lucide="layout-dashboard" class="w-5 h-5 flex-shrink-0"></i> <span class="sidebar-label fade-text">Dashboard</span>
                </a>
                
                <a href="#" title="My Stats" class="group w-full flex items-center gap-3 px-4 py-3.5 rounded-2xl font-bold bg-orange-50 dark:bg-slate-700 text-orange-700 dark:text-orange-400 transition-all overflow-hidden whitespace-nowrap">
                    <i data-lucide="bar-chart-2" class="w-5 h-5 flex-shrink-0"></i> <span class="sidebar-label fade-text">My Stats</span>
                </a>
                
                <a href="profile.jsp" title="View Profile" class="group w-full flex items-center gap-3 px-4 py-3.5 rounded-2xl font-medium text-slate-500 dark:text-slate-400 hover:bg-gray-50 dark:hover:bg-slate-700 hover:text-slate-900 dark:hover:text-white transition-all overflow-hidden whitespace-nowrap">
                    <i data-lucide="user" class="w-5 h-5 flex-shrink-0"></i> <span class="sidebar-label fade-text">View Profile</span>
                </a>
            </nav>
        </div>
        
        <div class="p-4 border-t border-gray-100 dark:border-slate-700 overflow-hidden">
            <a href="LogoutServlet" title="Logout" class="flex items-center gap-3 p-3 rounded-2xl hover:bg-red-50 dark:hover:bg-red-900/20 text-slate-500 dark:text-slate-400 hover:text-red-600 cursor-pointer transition-all">
                <div class="w-10 h-10 bg-white dark:bg-slate-700 border border-gray-200 dark:border-slate-600 rounded-full flex-shrink-0 flex items-center justify-center overflow-hidden">
                    <i data-lucide="log-out" class="w-5 h-5"></i>
                </div>
                <div class="flex-1 min-w-0 fade-text sidebar-label font-bold">Logout</div>
            </a>
        </div>
    </aside>

    <main class="flex-1 p-6 md:p-10 overflow-y-auto h-screen relative w-full transition-colors duration-300">
        <div class="max-w-4xl mx-auto pb-20">
            
            <header class="mb-10 flex flex-col md:flex-row md:justify-between md:items-end gap-4">
                <div>
                    <h1 class="text-3xl md:text-4xl font-black text-slate-900 dark:text-white tracking-tight">Weekly Progress</h1>
                    <p class="text-slate-500 dark:text-slate-400 mt-2 text-lg">Your activity over the last 7 days.</p>
                </div>
                
                <button onclick="toggleTheme()" class="p-3 bg-white dark:bg-slate-800 border border-gray-200 dark:border-slate-700 rounded-full text-slate-600 dark:text-slate-300 hover:text-orange-500 dark:hover:text-orange-400 shadow-sm transition-all hidden md:block">
                    <i data-lucide="moon" class="w-5 h-5 dark:hidden"></i>
                    <i data-lucide="sun" class="w-5 h-5 hidden dark:block"></i>
                </button>
            </header>

            <div class="bg-orange-100 dark:bg-slate-800 rounded-[2.5rem] p-8 md:p-10 border border-orange-200 dark:border-slate-700 shadow-[0_10px_40px_rgba(249,115,22,0.1)] dark:shadow-none relative overflow-hidden transition-colors duration-300">
                
                <div class="flex flex-col md:flex-row justify-between items-start md:items-center mb-8 gap-4">
                    <div>
                        <div class="flex items-center gap-2 mb-1">
                            <span class="w-3 h-3 bg-orange-500 rounded-full"></span>
                            <span class="text-sm font-bold text-orange-800 dark:text-orange-400 uppercase tracking-wider">This Week</span>
                        </div>
                        <h2 class="text-4xl font-black text-slate-900 dark:text-white"><%= totalWeeklyXP %> <span class="text-lg font-medium text-slate-600 dark:text-slate-400">XP Earned</span></h2>
                    </div>
                    <div class="bg-white/80 dark:bg-slate-700/50 p-3 rounded-xl border border-orange-200 dark:border-slate-600 shadow-sm backdrop-blur-sm">
                        <i data-lucide="trending-up" class="w-6 h-6 text-orange-600 dark:text-orange-400"></i>
                    </div>
                </div>

                <div class="relative h-64 w-full">
                    <canvas id="xpChart"></canvas>
                </div>
            </div>

        </div>
    </main>

    <script>
        lucide.createIcons();

        function toggleTheme() {
            if (document.documentElement.classList.contains('dark')) {
                document.documentElement.classList.remove('dark');
                localStorage.theme = 'light';
            } else {
                document.documentElement.classList.add('dark');
                localStorage.theme = 'dark';
            }
        }

        function toggleMobileMenu() {
            const menu = document.getElementById('mobile-menu');
            if(menu.classList.contains('translate-x-full')) { menu.classList.remove('translate-x-full'); menu.classList.add('translate-x-0'); }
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

        const ctx = document.getElementById('xpChart').getContext('2d');
        
        let gradient = ctx.createLinearGradient(0, 0, 0, 400);
        gradient.addColorStop(0, 'rgba(249, 115, 22, 0.6)'); 
        gradient.addColorStop(1, 'rgba(249, 115, 22, 0)');

        new Chart(ctx, {
            type: 'line',
            data: {
                labels: [<%= chartLabels %>],
                datasets: [{
                    label: 'XP Gained',
                    data: [<%= chartData %>],
                    borderColor: '#ea580c', 
                    backgroundColor: gradient,
                    borderWidth: 3,
                    pointBackgroundColor: '#fff',
                    pointBorderColor: '#ea580c',
                    pointRadius: 6,
                    pointHoverRadius: 8,
                    fill: true,
                    tension: 0.3 
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: { display: false },
                    tooltip: {
                        backgroundColor: '#ffffff', 
                        titleColor: '#0f172a',      
                        bodyColor: '#334155',       
                        borderColor: '#fed7aa',     
                        borderWidth: 1,
                        padding: 12,
                        titleFont: { family: "'Plus Jakarta Sans', sans-serif", weight: 'bold' },
                        bodyFont: { family: "'Plus Jakarta Sans', sans-serif" },
                        displayColors: false,
                        callbacks: {
                            label: function(context) {
                                return context.parsed.y + ' XP';
                            }
                        }
                    }
                },
                scales: {
                    y: {
                        beginAtZero: true,
                        suggestedMax: <%= suggestedMax %>,
                        grid: { color: '#fed7aa' }, 
                        ticks: { 
                            color: '#9a3412',
                            font: { family: "'Plus Jakarta Sans', sans-serif", weight: '500' },
                            stepSize: 50,
                            precision: 0 
                        }
                    },
                    x: {
                        grid: { display: false },
                        ticks: { 
                            color: '#9a3412',
                            font: { family: "'Plus Jakarta Sans', sans-serif", weight: '500' } 
                        }
                    }
                }
            }
        });
    </script>
</body>
</html>