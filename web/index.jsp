<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login - Gymbara</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="https://unpkg.com/lucide@latest"></script>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>body { font-family: 'Plus Jakarta Sans', sans-serif; }</style>
</head>
<body class="bg-gray-100 flex items-center justify-center min-h-screen">

    <div class="bg-white rounded-[2rem] shadow-xl w-full max-w-md p-10 m-4">
        <div class="flex flex-col items-center mb-8">
            <div class="w-16 h-16 bg-orange-50 rounded-2xl flex items-center justify-center mb-4">
                <img src="images/gymbara_logo.png" alt="Logo" class="w-10 h-10 object-contain">
            </div>
            <h1 class="text-2xl font-black text-slate-900 tracking-tight">GYM<span class="text-orange-600">BARA</span></h1>
        </div>

        <form action="AuthServlet" method="POST" class="space-y-5">
            <input type="hidden" name="action" value="login">

            <div>
                <label class="block text-xs font-bold text-slate-400 uppercase tracking-wider mb-2 ml-1">Email</label>
                <input type="email" name="email" required placeholder="try 'aliff@gmail.com'" 
                       class="w-full px-5 py-4 bg-gray-50 border-2 border-gray-300 rounded-2xl focus:outline-none focus:border-orange-500 focus:bg-white transition-all font-bold text-slate-900 placeholder:text-slate-400">
            </div>

            <div class="relative">
                <label class="block text-xs font-bold text-slate-400 uppercase tracking-wider mb-2 ml-1">Password</label>
                <div class="relative">
                    <input type="password" id="login-pass" name="password" required placeholder="try '123'" 
                           class="w-full px-5 py-4 bg-gray-50 border-2 border-gray-300 rounded-2xl focus:outline-none focus:border-orange-500 focus:bg-white transition-all font-bold text-slate-900 placeholder:text-slate-400 pr-12">
                    
                    <button type="button" onclick="togglePassword('login-pass', 'login-icon')" 
                            class="absolute right-4 top-1/2 transform -translate-y-1/2 text-slate-400 hover:text-orange-600 transition-colors">
                        <i id="login-icon" data-lucide="eye" class="w-5 h-5"></i>
                    </button>
                </div>
            </div>

            <button type="submit" class="w-full py-4 bg-orange-600 hover:bg-orange-700 text-white rounded-2xl font-bold text-lg shadow-lg shadow-orange-200 transition-transform active:scale-95">
                Login
            </button>
        </form>

        <div class="mt-8 text-center">
            <p class="text-slate-500 font-medium">New user? <a href="register.jsp" class="text-orange-600 font-bold hover:underline">Create Account</a></p>
        </div>
        
        <% if(request.getParameter("error") != null) { %>
            <p class="mt-4 text-center text-red-500 font-bold bg-red-50 p-3 rounded-xl">Invalid email or password!</p>
        <% } %>
        <% if(request.getParameter("status") != null) { %>
            <p class="mt-4 text-center text-green-600 font-bold bg-green-50 p-3 rounded-xl">Account created! Please login.</p>
        <% } %>
    </div>

    <script>
        lucide.createIcons();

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
    </script>
</body>
</html>