import os
import django
from datetime import date

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'portfolio_project.settings')
django.setup()

from portfolio.models import Skill, Education, Certification, Project

# Create Skills
skills = [
    {'name': 'JavaScript', 'category': 'language', 'proficiency': 85},
    {'name': 'HTML5', 'category': 'language', 'proficiency': 90},
    {'name': 'CSS', 'category': 'language', 'proficiency': 88},
    {'name': 'React.js', 'category': 'frontend', 'proficiency': 80},
    {'name': 'Node.js', 'category': 'backend', 'proficiency': 75},
    {'name': 'MongoDB', 'category': 'database', 'proficiency': 70},
    {'name': 'Django', 'category': 'backend', 'proficiency': 85},
    {'name': 'Bootstrap', 'category': 'frontend', 'proficiency': 90},
]

for skill_data in skills:
    Skill.objects.get_or_create(**skill_data)

# Create Education
Education.objects.get_or_create(
    degree='Bachelor of Science in Applied Physics and Computer Science',
    institution='Multimedia University of Kenya',
    location='Nairobi, Kenya',
    start_year=2019,
    end_year=2023,
    description='Specialized in software development and computational physics.'
)

# Create Certifications
certifications = [
    {'title': 'Software Development Certification', 'issuer': 'eMobilis Mobile Technology Institute', 'issue_date': date(2023, 6, 15)},
    {'title': 'Cisco Networking Academy', 'issuer': 'Cisco', 'issue_date': date(2022, 11, 20)},
    {'title': 'Digital Empowerment Certification', 'issuer': 'County Government of Nyamira', 'issue_date': date(2023, 8, 10)},
]

for cert_data in certifications:
    Certification.objects.get_or_create(**cert_data)

# Create Projects
projects = [
    {'title': 'Community Based Organisation App', 'description': 'Full-stack web application for Eagles of Mercy organization.', 'technologies': 'React Django MongoDB', 'featured': True},
    {'title': 'E-Commerce Frontend Demo', 'description': 'Mock e-commerce interface with cart management.', 'technologies': 'Django JavaScript Bootstrap', 'featured': True},
    {'title': 'Portfolio Website', 'description': 'Personal portfolio website with Django backend.', 'technologies': 'Django Bootstrap JavaScript', 'featured': True},
]

for proj_data in projects:
    Project.objects.get_or_create(**proj_data)

print("✅ Sample data created successfully!")
