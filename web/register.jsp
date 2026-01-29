<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Register - Gymbara</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="https://unpkg.com/lucide@latest"></script>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>body { font-family: 'Plus Jakarta Sans', sans-serif; }</style>
</head>
<body class="bg-gray-100 flex items-center justify-center min-h-screen py-10">

    <div class="bg-white rounded-[2rem] shadow-xl w-full max-w-md p-10 m-4">
        <div class="text-center mb-8">
            <h1 class="text-2xl font-black text-slate-900">Create Account</h1>
            <p class="text-slate-400 font-medium">Enter your details</p>
        </div>

        <form action="AuthServlet" method="POST" class="space-y-4">
            <input type="hidden" name="action" value="register">

            <div>
                <label class="block text-xs font-bold text-slate-400 uppercase tracking-wider mb-2 ml-1">Email</label>
                <input type="email" name="email" placeholder="e.g. aliff@student.uitm.edu.my" required 
                       class="w-full px-4 py-3 bg-gray-50 border-2 border-gray-200 rounded-xl focus:border-orange-500 focus:bg-white outline-none font-bold text-slate-900 placeholder:text-slate-400">
            </div>

            <div>
                <label class="block text-xs font-bold text-slate-400 uppercase tracking-wider mb-2 ml-1">Username</label>
                <input type="text" name="username" placeholder="e.g. Aliff" required 
                       class="w-full px-4 py-3 bg-gray-50 border-2 border-gray-200 rounded-xl focus:border-orange-500 focus:bg-white outline-none font-bold text-slate-900 placeholder:text-slate-400">
            </div>

            <div>
                <label class="block text-xs font-bold text-slate-400 uppercase tracking-wider mb-2 ml-1">Password</label>
                <div class="relative">
                    <input type="password" id="reg-pass" name="password" required 
                           class="w-full px-4 py-3 bg-gray-50 border-2 border-gray-200 rounded-xl focus:border-orange-500 focus:bg-white outline-none font-bold text-slate-900 placeholder:text-slate-400 pr-12">
                    
                    <button type="button" onclick="togglePassword('reg-pass', 'reg-icon')" 
                            class="absolute right-4 top-1/2 transform -translate-y-1/2 text-slate-400 hover:text-orange-600 transition-colors">
                        <i id="reg-icon" data-lucide="eye" class="w-5 h-5"></i>
                    </button>
                </div>
            </div>

            <hr class="border-gray-100 my-4">

            <div class="grid grid-cols-2 gap-4">
                <div>
                    <label class="block text-xs font-bold text-slate-400 uppercase tracking-wider mb-2 ml-1">Age</label>
                    <input type="number" name="age" required 
                           class="w-full px-4 py-3 bg-gray-50 border-2 border-gray-200 rounded-xl focus:border-orange-500 focus:bg-white outline-none font-bold text-slate-900">
                </div>
                <div>
                    <label class="block text-xs font-bold text-slate-400 uppercase tracking-wider mb-2 ml-1">Weight (kg)</label>
                    <input type="number" step="0.1" name="weight" required 
                           class="w-full px-4 py-3 bg-gray-50 border-2 border-gray-200 rounded-xl focus:border-orange-500 focus:bg-white outline-none font-bold text-slate-900">
                </div>
                <div>
                    <label class="block text-xs font-bold text-slate-400 uppercase tracking-wider mb-2 ml-1">Height (cm)</label>
                    <input type="number" step="0.1" name="height" required 
                           class="w-full px-4 py-3 bg-gray-50 border-2 border-gray-200 rounded-xl focus:border-orange-500 focus:bg-white outline-none font-bold text-slate-900">
                </div>
                <div>
                    <label class="block text-xs font-bold text-slate-400 uppercase tracking-wider mb-2 ml-1">Body Fat %</label>
                    <input type="number" step="0.1" name="body_fat" placeholder="Optional" 
                           class="w-full px-4 py-3 bg-gray-50 border-2 border-gray-200 rounded-xl focus:border-orange-500 focus:bg-white outline-none font-bold text-slate-900 placeholder:text-slate-400">
                </div>
            </div>

            <button type="submit" class="w-full py-4 bg-orange-600 hover:bg-orange-700 text-white rounded-2xl font-bold text-lg shadow-lg shadow-orange-200 mt-4 transition-transform active:scale-95">
                Sign Up
            </button>
        </form>

        <div class="mt-6 text-center">
            <a href="index.jsp" class="text-slate-400 font-bold hover:text-orange-600 text-sm">Back to Login</a>
        </div>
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