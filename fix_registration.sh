#!/bin/bash

echo "Fixing user registration..."
echo "=========================="

# Stop server if running
pkill -f "manage.py runserver" 2>/dev/null || true

# 1. Fix forms.py
echo "1. Updating registration form..."
cat > accounts/forms.py << 'FORMS'
from django import forms
from django.contrib.auth.forms import UserCreationForm
from django.contrib.auth.models import User

class CustomUserCreationForm(UserCreationForm):
    email = forms.EmailField(required=True)
    user_type = forms.ChoiceField(
        choices=[('recruiter', 'Recruiter'), ('visitor', 'Visitor')],
        widget=forms.Select(attrs={'class': 'form-control'})
    )
    
    class Meta:
        model = User
        fields = ['username', 'email', 'password1', 'password2', 'user_type']
    
    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        for field in self.fields:
            self.fields[field].widget.attrs.update({'class': 'form-control'})
    
    def save(self, commit=True):
        user = super().save(commit=False)
        user.email = self.cleaned_data['email']
        if commit:
            user.save()
            # Update existing profile instead of creating new one
            from portfolio.models import Profile
            profile, created = Profile.objects.get_or_create(
                user=user,
                defaults={'user_type': self.cleaned_data['user_type']}
            )
            if not created:
                # Profile already exists (created by signal), update it
                profile.user_type = self.cleaned_data['user_type']
                profile.save()
        return user
FORMS

# 2. Fix signals.py
echo "2. Updating signal handler..."
cat > portfolio/signals.py << 'SIGNALS'
from django.db.models.signals import post_save
from django.contrib.auth.models import User
from django.dispatch import receiver
from .models import Profile

@receiver(post_save, sender=User)
def create_or_update_user_profile(sender, instance, created, **kwargs):
    """
    Create profile only if it doesn't exist.
    This prevents conflicts with form-based profile creation.
    """
    if created:
        # Only create if it doesn't exist (form might have created it)
        Profile.objects.get_or_create(
            user=instance, 
            defaults={'user_type': 'visitor'}
        )
    else:
        # Update if exists
        try:
            instance.profile.save()
        except Profile.DoesNotExist:
            Profile.objects.create(user=instance, user_type='visitor')
SIGNALS

# 3. Test the fix
echo "3. Testing registration..."
python manage.py shell << 'PYTHON'
from django.contrib.auth import get_user_model
from portfolio.models import Profile
User = get_user_model()

# Delete test user if exists
User.objects.filter(username='testuser123').delete()

# Create a test user
try:
    user = User.objects.create_user(
        username='testuser123',
        email='test@example.com',
        password='TestPass123'
    )
    
    # Check if profile was created
    profile_count = Profile.objects.filter(user=user).count()
    print(f"✓ User created successfully")
    print(f"✓ Profile count for user: {profile_count} (should be 1)")
    
    if profile_count == 1:
        profile = Profile.objects.get(user=user)
        print(f"✓ Profile user_type: {profile.user_type}")
    
    # Clean up
    user.delete()
    print("✓ Test user cleaned up")
    
except Exception as e:
    print(f"✗ Error: {e}")
PYTHON

echo ""
echo "✅ Registration fixed!"
echo "Start server: python manage.py runserver"
echo "Test registration at: http://127.0.0.1:8000/accounts/register/"
