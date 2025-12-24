#!/bin/bash

echo "Fixing update_profile error..."
echo "=============================="

# 1. Add the missing import at top of views.py if needed
echo "1. Checking imports..."
if ! grep -q "from django.contrib.auth.decorators import login_required" portfolio/views.py; then
    sed -i '1s/^/from django.contrib.auth.decorators import login_required\n/' portfolio/views.py
fi

# 2. Add update_profile function
echo "2. Adding update_profile function..."
cat >> portfolio/views.py << 'PROFILE'

@login_required
def update_profile(request):
    """Update user profile"""
    from django.contrib import messages
    from django.shortcuts import redirect
    from .forms import ProfileUpdateForm
    from .models import Profile
    
    # Get or create profile
    profile, created = Profile.objects.get_or_create(user=request.user)
    
    if request.method == 'POST':
        form = ProfileUpdateForm(request.POST, request.FILES, instance=profile)
        if form.is_valid():
            form.save()
            messages.success(request, 'Profile updated successfully!')
            return redirect('dashboard')
    else:
        form = ProfileUpdateForm(instance=profile)
    
    return render(request, 'portfolio/update_profile.html', {
        'title': 'Update Profile',
        'form': form
    })
PROFILE

# 3. Make sure ProfileUpdateForm exists
echo "3. Checking ProfileUpdateForm..."
if ! grep -q "class ProfileUpdateForm" portfolio/forms.py; then
    cat >> portfolio/forms.py << 'FORM'

class ProfileUpdateForm(forms.ModelForm):
    class Meta:
        model = Profile
        fields = ['phone', 'address', 'github_url', 'linkedin_url', 'profile_image', 'bio']
        widgets = {
            'phone': forms.TextInput(attrs={'class': 'form-control'}),
            'address': forms.Textarea(attrs={'class': 'form-control', 'rows': 3}),
            'github_url': forms.URLInput(attrs={'class': 'form-control'}),
            'linkedin_url': forms.URLInput(attrs={'class': 'form-control'}),
            'bio': forms.Textarea(attrs={'class': 'form-control', 'rows': 5}),
        }
FORM
fi

# 4. Test the fix
echo "4. Testing..."
python3 -c "
try:
    from portfolio.views import update_profile
    print('✅ update_profile function exists')
except AttributeError as e:
    print(f'❌ Error: {e}')
"

echo ""
echo "✅ Fix applied!"
echo "Start server: python manage.py runserver"
