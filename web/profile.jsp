<%@page import="java.sql.*"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="com.gymbara.db.DBConnection"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String username = (String) session.getAttribute("user");
    if (username == null) {
        response.sendRedirect("index.jsp");
        return;
    }

    String email = "";
    String password = ""; 
    int xp = 0;
    int streak = 0; 
    double weight = 0;
    double height = 0;
    double bodyFat = 0;
    int age = 21; 
    int level = 1;
    String joinedDate = "September 2025"; 

    try {
        Connection con = DBConnection.getConnection();
        PreparedStatement ps = con.prepareStatement("SELECT * FROM users WHERE username=?");
        ps.setString(1, username);
        ResultSet rs = ps.executeQuery();
        
        if (rs.next()) {
            email = rs.getString("email");
            password = rs.getString("password");
            xp = rs.getInt("total_xp");
            streak = rs.getInt("current_streak");
            weight = rs.getDouble("weight");
            height = rs.getDouble("height");
            bodyFat = rs.getDouble("body_fat");
            age = rs.getInt("age");
            
            level = 1 + (xp / 500); 
            
            Date dbDate = rs.getDate("join_date");
            if (dbDate != null) {
                SimpleDateFormat sdf = new SimpleDateFormat("MMMM yyyy");
                joinedDate = sdf.format(dbDate);
            }
        }
    } catch (Exception e) { e.printStackTrace(); }

    String rank = "Newbie";
    String rankImg = "newbie.png";
    String rankColor = "bg-gray-200 text-gray-600 dark:bg-slate-700 dark:text-slate-300";
    
    if (xp >= 50000) { rank = "Beast"; rankImg = "beast.png"; rankColor = "bg-purple-600 text-white"; }
    else if (xp >= 20000) { rank = "Pro"; rankImg = "pro.png"; rankColor = "bg-red-500 text-white"; }
    else if (xp >= 5000) { rank = "Gymrat"; rankImg = "gymrat.png"; rankColor = "bg-orange-500 text-white"; }
    else if (xp >= 1000) { rank = "Amateur"; rankImg = "amateur.png"; rankColor = "bg-blue-500 text-white"; }

    double bmi = 0;
    String bmiCategory = "N/A";
    String bmiColor = "bg-gray-50 text-gray-600";
    
    if (height > 0 && weight > 0) {
        double heightInMeters = height / 100.0;
        bmi = weight / (heightInMeters * heightInMeters);
        bmi = Math.round(bmi * 10.0) / 10.0; 
        
        if (bmi < 18.5) {
            bmiCategory = "Underweight";
            bmiColor = "bg-blue-50 dark:bg-blue-900/20 text-blue-600 dark:text-blue-400 border-blue-200 dark:border-blue-800";
        } else if (bmi < 25) {
            bmiCategory = "Healthy Weight";
            bmiColor = "bg-green-50 dark:bg-green-900/20 text-green-600 dark:text-green-400 border-green-200 dark:border-green-800";
        } else if (bmi < 30) {
            bmiCategory = "Overweight";
            bmiColor = "bg-orange-50 dark:bg-orange-900/20 text-orange-600 dark:text-orange-400 border-orange-200 dark:border-orange-800";
        } else {
            bmiCategory = "Obese";
            bmiColor = "bg-red-50 dark:bg-red-900/20 text-red-600 dark:text-red-400 border-red-200 dark:border-red-800";
        }
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Profile - Gymbara</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="https://unpkg.com/lucide@latest"></script>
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
                    colors: { orange: { 50: '#fff7ed', 100: '#ffedd5', 500: '#f97316', 600: '#ea580c' } }
                }
            }
        }
    </script>
    <style>
        .sidebar-transition { transition: width 0.3s ease-in-out, padding 0.3s ease-in-out; }
        .fade-text { transition: opacity 0.2s ease-in-out, width 0.2s ease-in-out; white-space: nowrap; overflow: hidden; }
        .hide-scrollbar::-webkit-scrollbar { display: none; }
        .hide-scrollbar { -ms-overflow-style: none; scrollbar-width: none; }
        
        /* Tooltip Styles */
        .tooltip { visibility: hidden; opacity: 0; transition: opacity 0.2s; position: absolute; z-index: 50; width: 220px; bottom: 120%; left: 50%; margin-left: -110px; background-color: #1e293b; color: #fff; text-align: center; border-radius: 8px; padding: 10px; font-size: 12px; font-weight: 500; box-shadow: 0 10px 15px -3px rgba(0, 0, 0, 0.1); }
        .tooltip::after { content: ""; position: absolute; top: 100%; left: 50%; margin-left: -5px; border-width: 5px; border-style: solid; border-color: #1e293b transparent transparent transparent; }
        .has-tooltip:hover .tooltip { visibility: visible; opacity: 1; }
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
            <button onclick="toggleMobileMenu()" class="p-2 text-slate-600 dark:text-slate-400 hover:bg-gray-100 dark:hover:bg-slate-700 rounded-lg transition-colors">
                <i data-lucide="menu" class="w-6 h-6"></i>
            </button>
        </div>
    </div>

    <div id="mobile-menu" class="fixed inset-0 z-50 bg-white dark:bg-slate-800 transform translate-x-full transition-transform duration-300 md:hidden flex flex-col">
        <div class="p-4 border-b border-gray-100 dark:border-slate-700 flex justify-between items-center bg-white dark:bg-slate-800">
            <span class="font-bold text-lg text-slate-900 dark:text-white">Menu</span>
            <button onclick="toggleMobileMenu()" class="p-2 text-slate-500 dark:text-slate-400 hover:bg-gray-100 dark:hover:bg-slate-700 rounded-lg">
                <i data-lucide="x" class="w-6 h-6"></i>
            </button>
        </div>
        <nav class="p-4 space-y-2 flex-1 overflow-y-auto">
            <a href="dashboard.jsp" class="flex items-center gap-3 px-4 py-4 rounded-xl font-medium text-slate-600 dark:text-slate-300 hover:bg-gray-50 dark:hover:bg-slate-700">
                <i data-lucide="layout-dashboard" class="w-5 h-5"></i> Dashboard
            </a>
            <a href="stats.jsp" class="flex items-center gap-3 px-4 py-4 rounded-xl font-medium text-slate-600 dark:text-slate-300 hover:bg-gray-50 dark:hover:bg-slate-700">
                <i data-lucide="bar-chart-2" class="w-5 h-5"></i> My Stats
            </a>
            <a href="#" class="flex items-center gap-3 px-4 py-4 rounded-xl font-bold bg-orange-50 dark:bg-slate-700 text-orange-700 dark:text-orange-400">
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
                <span id="sidebar-logo-text" class="text-2xl font-black tracking-tight text-slate-900 dark:text-white fade-text">
                    GYM<span class="text-orange-500">BARA</span>
                </span>
            </div>

            <nav class="px-4 space-y-1">
                <a href="dashboard.jsp" title="Dashboard" class="group w-full flex items-center gap-3 px-4 py-3.5 rounded-2xl font-medium text-slate-500 dark:text-slate-400 hover:bg-gray-50 dark:hover:bg-slate-700 hover:text-slate-900 dark:hover:text-white transition-all overflow-hidden whitespace-nowrap">
                    <i data-lucide="layout-dashboard" class="w-5 h-5 flex-shrink-0"></i> <span class="sidebar-label fade-text">Dashboard</span>
                </a>
                <a href="stats.jsp" title="My Stats" class="group w-full flex items-center gap-3 px-4 py-3.5 rounded-2xl font-medium text-slate-500 dark:text-slate-400 hover:bg-gray-50 dark:hover:bg-slate-700 hover:text-slate-900 dark:hover:text-white transition-all overflow-hidden whitespace-nowrap">
                    <i data-lucide="bar-chart-2" class="w-5 h-5 flex-shrink-0"></i> <span class="sidebar-label fade-text">My Stats</span>
                </a>
                <a href="#" title="View Profile" class="group w-full flex items-center gap-3 px-4 py-3.5 rounded-2xl font-bold bg-orange-50 dark:bg-slate-700 text-orange-700 dark:text-orange-400 transition-all overflow-hidden whitespace-nowrap">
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
        <div class="max-w-4xl mx-auto pb-20 fade-in">
            
            <header class="mb-8 flex flex-col md:flex-row md:justify-between md:items-center gap-4">
                <div></div> <button onclick="toggleTheme()" class="p-3 bg-white dark:bg-slate-800 border border-gray-200 dark:border-slate-700 rounded-full text-slate-600 dark:text-slate-300 hover:text-orange-500 dark:hover:text-orange-400 shadow-sm transition-all hidden md:block self-end">
                    <i data-lucide="moon" class="w-5 h-5 dark:hidden"></i>
                    <i data-lucide="sun" class="w-5 h-5 hidden dark:block"></i>
                </button>
            </header>

            <div class="bg-orange-50 dark:bg-slate-800 rounded-[2.5rem] p-8 md:p-12 border border-orange-100 dark:border-slate-700 shadow-[0_10px_40px_rgba(249,115,22,0.06)] dark:shadow-none relative overflow-hidden mb-8 text-center transition-all">
                
                <div class="relative w-40 h-40 mx-auto mb-6">
                    <div class="w-full h-full rounded-full bg-white dark:bg-slate-700 p-2 shadow-xl ring-8 ring-white/50 dark:ring-slate-600/50">
                        <img src="images/<%= rankImg %>" class="w-full h-full object-cover rounded-full">
                    </div>
                </div>

                <h1 class="text-4xl font-black text-slate-900 dark:text-white mb-2"><%= username %></h1>
                <p class="text-slate-500 dark:text-slate-400 font-medium bg-white/60 dark:bg-slate-900/50 inline-block px-4 py-1 rounded-full text-sm mb-6">Member since <%= joinedDate %></p>
                
                <div class="flex justify-center mb-10">
                    <span class="px-8 py-2.5 rounded-full font-bold text-sm shadow-sm <%= rankColor %>">
                        <%= rank %>
                    </span>
                </div>

                <div class="flex justify-center items-center gap-8 md:gap-12 border-t border-orange-200/50 dark:border-slate-600 pt-8 max-w-lg mx-auto">
                    <div class="text-center">
                        <span class="block text-5xl font-black text-slate-900 dark:text-white"><%= level %></span>
                        <div class="has-tooltip relative cursor-help inline-flex items-center gap-1 justify-center mt-2">
                            <span class="text-xs font-bold text-slate-400 uppercase tracking-widest block">Level</span>
                            <i data-lucide="help-circle" class="w-3 h-3 text-slate-400"></i>
                            <div class="tooltip bottom-full mb-2">Level = 1 + (Total XP / 500). Gain XP to level up!</div>
                        </div>
                    </div>
                    <div class="h-12 w-px bg-orange-200 dark:bg-slate-600"></div> 
                    <div class="text-center">
                        <span class="block text-5xl font-black text-orange-600 dark:text-orange-400 flex items-center justify-center gap-1">
                            <%= streak %> <i data-lucide="flame" class="w-6 h-6 fill-current"></i>
                        </span>
                        <span class="text-xs font-bold text-slate-400 uppercase tracking-widest mt-2 block">Streak</span>
                    </div>
                    <div class="h-12 w-px bg-orange-200 dark:bg-slate-600"></div> 
                    <div class="text-center">
                        <span class="block text-5xl font-black text-slate-900 dark:text-white"><%= xp %></span>
                        <span class="text-xs font-bold text-slate-400 uppercase tracking-widest mt-2 block">Total XP</span>
                    </div>
                </div>
            </div>

            <div class="bg-white dark:bg-slate-800 rounded-3xl p-8 border border-gray-100 dark:border-slate-700 shadow-sm mb-6 transition-all">
                <div class="flex items-center justify-between mb-6">
                    <h3 class="text-xl font-bold text-slate-900 dark:text-white flex items-center gap-3">
                        <div class="p-2 bg-blue-50 dark:bg-blue-900/20 text-blue-600 dark:text-blue-400 rounded-xl"><i data-lucide="user" class="w-6 h-6"></i></div>
                        Personal Details
                    </h3>
                    <button onclick="openPersonalModal()" class="p-2 bg-blue-50 dark:bg-blue-900/30 hover:bg-blue-100 dark:hover:bg-blue-900/50 text-blue-600 dark:text-blue-400 rounded-xl transition-colors">
                        <i data-lucide="pencil" class="w-4 h-4"></i>
                    </button>
                </div>
                <div class="space-y-1">
                    <div class="flex justify-between items-center p-4 hover:bg-gray-50 dark:hover:bg-slate-700 rounded-2xl transition-colors text-slate-900 dark:text-white">
                        <span class="text-slate-500 dark:text-slate-400 font-medium text-sm">Full Name</span>
                        <span class="font-bold"><%= username %></span>
                    </div>
                    <div class="flex justify-between items-center p-4 hover:bg-gray-50 dark:hover:bg-slate-700 rounded-2xl transition-colors text-slate-900 dark:text-white">
                        <span class="text-slate-500 dark:text-slate-400 font-medium text-sm">Age</span>
                        <span class="font-bold"><%= age %></span>
                    </div>
                    <div class="flex justify-between items-center p-4 hover:bg-gray-50 dark:hover:bg-slate-700 rounded-2xl transition-colors text-slate-900 dark:text-white">
                        <span class="text-slate-500 dark:text-slate-400 font-medium text-sm">Email</span>
                        <span class="font-bold"><%= email %></span>
                    </div>
                    <div class="flex justify-between items-center p-4 hover:bg-gray-50 dark:hover:bg-slate-700 rounded-2xl transition-colors text-slate-900 dark:text-white">
                        <span class="text-slate-500 dark:text-slate-400 font-medium text-sm">Password</span>
                        <span class="font-bold text-xl leading-none pt-2">••••••</span>
                    </div>
                </div>
            </div>

            <div class="bg-white dark:bg-slate-800 rounded-3xl p-8 border border-gray-100 dark:border-slate-700 shadow-sm transition-all">
                <div class="flex items-center justify-between mb-6">
                    <h3 class="text-xl font-bold text-slate-900 dark:text-white flex items-center gap-3">
                        <div class="p-2 bg-green-50 dark:bg-green-900/20 text-green-600 dark:text-green-400 rounded-xl"><i data-lucide="activity" class="w-6 h-6"></i></div>
                        Body Metrics
                    </h3>
                    <button onclick="openMetricsModal()" class="p-2 bg-green-50 dark:bg-green-900/30 hover:bg-green-100 dark:hover:bg-green-900/50 text-green-600 dark:text-green-400 rounded-xl transition-colors">
                        <i data-lucide="pencil" class="w-4 h-4"></i>
                    </button>
                </div>
                
                <div class="grid grid-cols-1 md:grid-cols-4 gap-4">
                    <div class="p-5 bg-blue-50/50 dark:bg-blue-900/10 rounded-2xl border border-blue-100/50 dark:border-blue-800/30 flex flex-col items-center">
                        <span class="text-blue-900/60 dark:text-blue-300 font-bold text-xs uppercase tracking-wider mb-2">Weight</span>
                        <div class="text-3xl font-black text-blue-900 dark:text-blue-100"><%= weight %> <span class="text-lg text-blue-400 dark:text-blue-500">kg</span></div>
                    </div>
                    <div class="p-5 bg-purple-50/50 dark:bg-purple-900/10 rounded-2xl border border-purple-100/50 dark:border-purple-800/30 flex flex-col items-center">
                        <span class="text-purple-900/60 dark:text-purple-300 font-bold text-xs uppercase tracking-wider mb-2">Height</span>
                        <div class="text-3xl font-black text-purple-900 dark:text-purple-100"><%= height %> <span class="text-lg text-purple-400 dark:text-purple-500">cm</span></div>
                    </div>
                    <div class="p-5 bg-orange-50/50 dark:bg-orange-900/10 rounded-2xl border border-orange-100/50 dark:border-orange-800/30 flex flex-col items-center">
                        <span class="text-orange-900/60 dark:text-orange-300 font-bold text-xs uppercase tracking-wider mb-2">Body Fat</span>
                        <div class="text-3xl font-black text-orange-900 dark:text-orange-100"><%= bodyFat %> <span class="text-lg text-orange-400 dark:text-orange-500">%</span></div>
                    </div>
                    <div class="p-5 <%= bmiColor %> rounded-2xl border flex flex-col items-center justify-center transition-all">
                        <span class="font-bold text-xs uppercase tracking-wider mb-2 opacity-70">BMI Score</span>
                        <div class="text-3xl font-black"><%= bmi %></div>
                        <span class="text-[10px] font-bold uppercase tracking-widest mt-1"><%= bmiCategory %></span>
                    </div>
                </div>
            </div>

        </div>
    </main>

    <div id="personal-modal" class="fixed inset-0 bg-slate-900/40 backdrop-blur-sm z-50 hidden flex items-center justify-center p-6">
        <div class="bg-white dark:bg-slate-800 rounded-[2rem] p-8 max-w-md w-full shadow-2xl relative">
            <h2 class="text-2xl font-black text-slate-900 dark:text-white mb-6">Edit Personal Info</h2>
            
            <form action="UpdateProfileServlet" method="POST" class="space-y-4">
                <input type="hidden" name="form_type" value="personal">
                
                <div>
                    <label class="block text-xs font-bold text-slate-400 uppercase tracking-wider mb-2 ml-1">Full Name</label>
                    <input type="text" value="<%= username %>" disabled class="w-full px-4 py-3 bg-gray-100 dark:bg-slate-700 border border-gray-200 dark:border-slate-600 rounded-xl font-bold text-slate-500 cursor-not-allowed">
                    <p class="text-[10px] text-slate-400 mt-1 ml-1">*Username cannot be changed</p>
                </div>
                <div>
                    <label class="block text-xs font-bold text-slate-400 uppercase tracking-wider mb-2 ml-1">Age</label>
                    <input type="number" name="age" value="<%= age %>" required class="w-full px-4 py-3 bg-gray-50 dark:bg-slate-700 border border-gray-200 dark:border-slate-600 rounded-xl font-bold text-slate-900 dark:text-white">
                </div>
                <div>
                    <label class="block text-xs font-bold text-slate-400 uppercase tracking-wider mb-2 ml-1">Email</label>
                    <input type="email" name="email" value="<%= email %>" required class="w-full px-4 py-3 bg-gray-50 dark:bg-slate-700 border border-gray-200 dark:border-slate-600 rounded-xl font-bold text-slate-900 dark:text-white">
                </div>
                
                <div class="relative">
                    <label class="block text-xs font-bold text-slate-400 uppercase tracking-wider mb-2 ml-1">Password</label>
                    <div class="relative">
                        <input type="password" id="modal-pass" name="password" value="<%= password %>" required class="w-full px-4 py-3 bg-gray-50 dark:bg-slate-700 border border-gray-200 dark:border-slate-600 rounded-xl font-bold text-slate-900 dark:text-white pr-12">
                        <button type="button" onclick="togglePassword('modal-pass', 'modal-icon')" class="absolute right-4 top-1/2 transform -translate-y-1/2 text-slate-400 hover:text-orange-600 transition-colors">
                            <i id="modal-icon" data-lucide="eye" class="w-5 h-5"></i>
                        </button>
                    </div>
                </div>
                
                <div class="flex gap-3 mt-6">
                    <button type="button" onclick="closePersonalModal()" class="flex-1 py-3 bg-gray-100 dark:bg-slate-700 hover:bg-gray-200 dark:hover:bg-slate-600 text-slate-600 dark:text-white font-bold rounded-xl">Cancel</button>
                    <button type="submit" class="flex-1 py-3 bg-blue-600 hover:bg-blue-700 text-white font-bold rounded-xl shadow-lg shadow-blue-200 dark:shadow-none">Save</button>
                </div>
            </form>
        </div>
    </div>

    <div id="metrics-modal" class="fixed inset-0 bg-slate-900/40 backdrop-blur-sm z-50 hidden flex items-center justify-center p-6">
        <div class="bg-white dark:bg-slate-800 rounded-[2rem] p-8 max-w-md w-full shadow-2xl relative">
            <h2 class="text-2xl font-black text-slate-900 dark:text-white mb-6">Update Body Metrics</h2>
            
            <form action="UpdateProfileServlet" method="POST" class="space-y-4">
                <input type="hidden" name="form_type" value="metrics">
                
                <div class="grid grid-cols-2 gap-4">
                    <div class="col-span-2">
                        <label class="block text-xs font-bold text-slate-400 uppercase tracking-wider mb-2 ml-1">Weight (kg)</label>
                        <input type="number" step="0.1" name="weight" value="<%= weight %>" required class="w-full px-4 py-3 bg-gray-50 dark:bg-slate-700 border border-gray-200 dark:border-slate-600 rounded-xl font-bold text-slate-900 dark:text-white">
                    </div>
                    <div class="col-span-2">
                        <label class="block text-xs font-bold text-slate-400 uppercase tracking-wider mb-2 ml-1">Height (cm)</label>
                        <input type="number" step="0.1" name="height" value="<%= height %>" required class="w-full px-4 py-3 bg-gray-50 dark:bg-slate-700 border border-gray-200 dark:border-slate-600 rounded-xl font-bold text-slate-900 dark:text-white">
                    </div>
                    <div class="col-span-2">
                        <label class="block text-xs font-bold text-slate-400 uppercase tracking-wider mb-2 ml-1">Body Fat %</label>
                        <input type="number" step="0.1" name="body_fat" value="<%= bodyFat %>" class="w-full px-4 py-3 bg-gray-50 dark:bg-slate-700 border border-gray-200 dark:border-slate-600 rounded-xl font-bold text-slate-900 dark:text-white">
                    </div>
                </div>
                
                <div class="flex gap-3 mt-6">
                    <button type="button" onclick="closeMetricsModal()" class="flex-1 py-3 bg-gray-100 dark:bg-slate-700 hover:bg-gray-200 dark:hover:bg-slate-600 text-slate-600 dark:text-white font-bold rounded-xl">Cancel</button>
                    <button type="submit" class="flex-1 py-3 bg-green-600 hover:bg-green-700 text-white font-bold rounded-xl shadow-lg shadow-green-200 dark:shadow-none">Save</button>
                </div>
            </form>
        </div>
    </div>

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
            if (menu.classList.contains('translate-x-full')) {
                menu.classList.remove('translate-x-full');
                menu.classList.add('translate-x-0');
            } else {
                menu.classList.add('translate-x-full');
                menu.classList.remove('translate-x-0');
            }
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

        function togglePassword(inputId, iconId) {
            const input = document.getElementById(inputId);
            const icon = document.getElementById(iconId);
            if (input.type === "password") {
                input.type = "text";
                icon.setAttribute('data-lucide', 'eye-off');
            } else {
                input.type = "password";
                icon.setAttribute('data-lucide', 'eye');
            }
            lucide.createIcons();
        }

        function openPersonalModal() { document.getElementById('personal-modal').classList.remove('hidden'); }
        function closePersonalModal() { document.getElementById('personal-modal').classList.add('hidden'); }
        function openMetricsModal() { document.getElementById('metrics-modal').classList.remove('hidden'); }
        function closeMetricsModal() { document.getElementById('metrics-modal').classList.add('hidden'); }
    </script>
</body>
</html>