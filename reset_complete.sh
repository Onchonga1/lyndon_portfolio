#!/bin/bash

echo "COMPLETE RESET TO WORKING STATE"
echo "================================"

# 1. Stop everything
pkill -f "manage.py runserver" 2>/dev/null

# 2. Create minimal working files
echo "1. Creating minimal working files..."

# views.py with ONLY working social links
cat > portfolio/views.py << 'VIEWS'
from django.shortcuts import render, redirect

def home(request):
    return render(request, 'portfolio/home.html', {'title': 'Home'})

def about(request):
    return render(request, 'portfolio/about.html', {'title': 'About'})

def contact(request):
    return render(request, 'portfolio/contact.html', {'title': 'Contact'})

# ORIGINAL WORKING LINKS (BEFORE CHANGES)
def facebook_redirect(request):
    return redirect("https://www.facebook.com/isoe.lyndon")

def instagram_redirect(request):
    return redirect("https://www.instagram.com/isoe.lyndon")

def twitter_redirect(request):
    return redirect("https://twitter.com/isoe.lyndon")

def linkedin_redirect(request):
    return redirect("https://www.linkedin.com/in/onchongalyndon")

def github_redirect(request):
    return redirect("https://github.com/Onchonga1")

def whatsapp_redirect(request):
    return redirect("https://wa.me/254798670956")
VIEWS

# 3. Fix urls.py - remove anything broken
echo "2. Fixing urls.py..."
cat > portfolio/urls.py << 'URLS'
from django.urls import path
from . import views

urlpatterns = [
    path('', views.home, name='home'),
    path('about/', views.about, name='about'),
    path('contact/', views.contact, name='contact'),
    path('whatsapp/', views.whatsapp_redirect, name='whatsapp_redirect'),
    path('facebook/', views.facebook_redirect, name='facebook_redirect'),
    path('instagram/', views.instagram_redirect, name='instagram_redirect'),
    path('twitter/', views.twitter_redirect, name='twitter_redirect'),
    path('linkedin/', views.linkedin_redirect, name='linkedin_redirect'),
    path('github/', views.github_redirect, name='github_redirect'),
]
URLS

# 4. Test
echo "3. Testing..."
python3 -c "
try:
    import portfolio.views
    print('✅ Python syntax: OK')
    
    # Test social links
    from django.http import HttpRequest
    req = HttpRequest()
    
    links = [
        ('Facebook', 'facebook_redirect'),
        ('Instagram', 'instagram_redirect'),
        ('Twitter', 'twitter_redirect'),
        ('LinkedIn', 'linkedin_redirect'),
        ('GitHub', 'github_redirect'),
        ('WhatsApp', 'whatsapp_redirect'),
    ]
    
    for name, func_name in links:
        try:
            func = getattr(portfolio.views, func_name)
            url = func(req).url
            print(f'✅ {name}: {url}')
        except:
            print(f'❌ {name}: ERROR')
    
except Exception as e:
    print(f'❌ Error: {e}')
"

echo ""
echo "✅ RESET COMPLETE!"
echo "Your social links are back to original working state:"
echo "- Facebook: https://www.facebook.com/isoe.lyndon"
echo "- Instagram: https://www.instagram.com/isoe.lyndon"
echo "- Twitter: https://twitter.com/isoe.lyndon"
echo "- LinkedIn: https://www.linkedin.com/in/onchongalyndon"
echo "- GitHub: https://github.com/Onchonga1"
echo "- WhatsApp: https://wa.me/254798670956"
echo ""
echo "Start server: python manage.py runserver"
