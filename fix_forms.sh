#!/bin/bash

echo "Fixing forms imports..."
echo "======================"

# Stop any running server
pkill -f "manage.py runserver" 2>/dev/null || true

# 1. Fix accounts/forms.py
echo "1. Creating complete accounts/forms.py..."
cat > accounts/forms.py << 'FORMS'
from django import forms
from django.contrib.auth.forms import AuthenticationForm, UserCreationForm
from django.contrib.auth.models import User

class CustomLoginForm(AuthenticationForm):
    remember_me = forms.BooleanField(
        required=False,
        initial=False,
        widget=forms.CheckboxInput(attrs={'class': 'form-check-input'})
    )
    
    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.fields['username'].widget.attrs.update({
            'class': 'form-control', 
            'placeholder': 'Username or Email'
        })
        self.fields['password'].widget.attrs.update({
            'class': 'form-control', 
            'placeholder': 'Password', 
            'id': 'password-field'
        })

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

# 2. Test the fix
echo "2. Testing imports..."
python3 -c "
import sys
sys.path.insert(0, '.')
try:
    from accounts.forms import CustomLoginForm, CustomUserCreationForm
    print('✅ SUCCESS: Both forms imported!')
    
    # Test form instantiation
    login_form = CustomLoginForm()
    register_form = CustomUserCreationForm()
    print('✅ SUCCESS: Forms can be instantiated')
    
    print(f'Login form fields: {list(login_form.fields.keys())}')
    print(f'Register form fields: {list(register_form.fields.keys())}')
    
except Exception as e:
    print(f'❌ ERROR: {e}')
    import traceback
    traceback.print_exc()
"

# 3. Check views.py
echo ""
echo "3. Checking views.py imports..."
head -15 accounts/views.py

echo ""
echo "✅ Forms fixed!"
echo "Start server with: python manage.py runserver"
