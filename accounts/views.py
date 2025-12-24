from django.shortcuts import render, redirect
from django.contrib.auth import login, logout, authenticate
from django.contrib import messages
from .forms import CustomLoginForm, CustomUserCreationForm

def login_view(request):
    if request.method == 'POST':
        form = CustomLoginForm(data=request.POST)
        if form.is_valid():
            user = form.get_user()
            login(request, user)
            
            # Set session to expire in 1 year if remember_me is checked
            if form.cleaned_data.get('remember_me'):
                request.session.set_expiry(31536000)  # 1 year in seconds
            else:
                request.session.set_expiry(0)
            
            messages.success(request, f'Welcome back, {user.username}!')
            return redirect('dashboard')
        else:
            messages.error(request, 'Invalid username or password.')
    else:
        form = CustomLoginForm()
    
    context = {
        'title': 'Login',
        'form': form,
    }
    return render(request, 'accounts/login.html', context)

def register_view(request):
    if request.method == 'POST':
        form = CustomUserCreationForm(request.POST)
        if form.is_valid():
            user = form.save()
            
            # Auto login after registration
            login(request, user)
            
            messages.success(request, f'Account created successfully! Welcome {user.username}!')
            return redirect('dashboard')
        else:
            # Pass form errors to template
            messages.error(request, 'Please correct the errors below.')
    else:
        form = CustomUserCreationForm()
    
    context = {
        'title': 'Register',
        'form': form,
    }
    return render(request, 'accounts/register.html', context)

def logout_view(request):
    logout(request)
    messages.success(request, 'You have been logged out successfully.')
    return redirect('home')
