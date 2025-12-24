#!/bin/bash

echo "Setting up Lyndon's Portfolio Website..."
echo "=========================================="

# Activate virtual environment
source venv/bin/activate 2>/dev/null || echo "Virtual environment not found, using system Python"

# Install requirements
pip install -r requirements.txt 2>/dev/null || pip install django pillow django-crispy-forms crispy-bootstrap5 django-widget-tweaks

# Run migrations
echo "Running migrations..."
python manage.py makemigrations
python manage.py migrate

# Create superuser
echo "Creating admin user..."
python manage.py shell << 'PYTHON'
from django.contrib.auth import get_user_model
from portfolio.models import Profile
User = get_user_model()

# Create admin user
if not User.objects.filter(username='admin').exists():
    admin = User.objects.create_superuser('admin', 'admin@example.com', 'admin123')
    profile = Profile.objects.get(user=admin)
    profile.user_type = 'admin'
    profile.save()
    print("Admin created: admin / admin123")

# Create recruiter user
if not User.objects.filter(username='recruiter').exists():
    recruiter = User.objects.create_user('recruiter', 'recruiter@example.com', 'recruiter123')
    profile = Profile.objects.get(user=recruiter)
    profile.user_type = 'recruiter'
    profile.company = 'Tech Recruiters Inc'
    profile.position = 'Recruitment Manager'
    profile.save()
    print("Recruiter created: recruiter / recruiter123")

# Create sample user
if not User.objects.filter(username='lyndon').exists():
    user = User.objects.create_user('lyndon', 'isoelyndon@gmail.com', 'password123')
    profile = Profile.objects.get(user=user)
    profile.user_type = 'admin'
    profile.phone = '+254798670956'
    profile.github_url = 'https://github.com/Onchonga1'
    profile.linkedin_url = 'https://linkedin.com/in/onchongalyndon'
    profile.save()
    print("User created: lyndon / password123")
PYTHON

# Create sample data
echo "Creating sample data..."
python create_sample_data.py

# Collect static files
echo "Collecting static files..."
python manage.py collectstatic --noinput

echo ""
echo "Setup complete!"
echo "=========================================="
echo "To start the server, run: python manage.py runserver"
echo ""
echo "Access the site at: http://127.0.0.1:8000"
echo "Admin login: admin / admin123"
echo "Recruiter login: recruiter / recruiter123"
echo "User login: lyndon / password123"
echo "=========================================="
