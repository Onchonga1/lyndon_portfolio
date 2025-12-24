from django.shortcuts import render, redirect, get_object_or_404
from django.contrib.auth.decorators import login_required
from django.contrib import messages
from django.core.mail import send_mail
from django.conf import settings
from django.utils import timezone
from .models import Skill, Education, Certification, Experience, Project, Document, Profile, Message
from .forms import ContactForm, DocumentUploadForm, ProfileUpdateForm, InstagramLoginForm

# Helper for copyright year
def get_copyright_year():
    return timezone.now().year

# Home page
def home(request):
    context = {
        'title': 'Home',
        'copyright_year': get_copyright_year(),
        'featured_projects': Project.objects.filter(featured=True)[:3],
        'experiences': Experience.objects.all().order_by('-start_date')[:3],
    }
    return render(request, 'portfolio/home.html', context)

# About page
def about(request):
    context = {
        'title': 'About',
        'copyright_year': get_copyright_year(),
        'educations': Education.objects.all().order_by('-end_year'),
        'certifications': Certification.objects.all().order_by('-issue_date'),
        'skills': Skill.objects.all(),
    }
    return render(request, 'portfolio/about.html', context)

# Sample works
def sample_works(request):
    context = {
        'title': 'Sample Works',
        'copyright_year': get_copyright_year(),
        'projects': Project.objects.all().order_by('-created_at'),
    }
    return render(request, 'portfolio/sample_works.html', context)

# Contact page with form to send message to admin
def contact(request):
    if request.method == 'POST':
        form = ContactForm(request.POST)
        if form.is_valid():
            message = form.save()
            
            # Send email notification to admin
            try:
                send_mail(
                    f'New Contact Message: {message.subject}',
                    f'From: {message.name} ({message.email})\n\n{message.message}',
                    settings.DEFAULT_FROM_EMAIL,
                    ['isoelyndon@gmail.com'],  # Your email
                    fail_silently=True,
                )
            except Exception as e:
                print(f"Email error: {e}")
            
            messages.success(request, 'Your message has been sent! I will get back to you soon.')
            return redirect('contact')
    else:
        form = ContactForm()
    
    context = {
        'title': 'Contact',
        'copyright_year': get_copyright_year(),
        'form': form,
    }
    return render(request, 'portfolio/contact.html', context)

# Dashboard with CRUD functionality
@login_required
def dashboard(request):
    user_documents = Document.objects.filter(user=request.user)
    
    if request.method == 'POST':
        form = DocumentUploadForm(request.POST, request.FILES)
        if form.is_valid():
            document = form.save(commit=False)
            document.user = request.user
            document.save()
            messages.success(request, 'Document uploaded successfully!')
            return redirect('dashboard')
    else:
        form = DocumentUploadForm()
    
    context = {
        'title': 'Dashboard',
        'copyright_year': get_copyright_year(),
        'documents': user_documents,
        'form': form,
        'profile': Profile.objects.filter(user=request.user).first(),
    }
    return render(request, 'portfolio/dashboard.html', context)

# Delete document (CRUD - Delete)
@login_required
def delete_document(request, document_id):
    if request.method == 'POST':
        document = get_object_or_404(Document, id=document_id, user=request.user)
        document.delete()
        messages.success(request, 'Document deleted successfully!')
    return redirect('dashboard')

# Update profile
@login_required
def update_profile(request):
    profile, created = Profile.objects.get_or_create(user=request.user)
    
    if request.method == 'POST':
        form = ProfileUpdateForm(request.POST, instance=profile)
        if form.is_valid():
            form.save()
            messages.success(request, 'Profile updated successfully!')
            return redirect('dashboard')
    else:
        form = ProfileUpdateForm(instance=profile)
    
    context = {
        'title': 'Update Profile',
        'copyright_year': get_copyright_year(),
        'form': form,
    }
    return render(request, 'portfolio/update_profile.html', context)

# Social media redirects
def facebook_redirect(request):
    return redirect("https://www.facebook.com/Isoe Lyndon")

def instagram_redirect(request):
    return redirect("https://www.instagram.com/isoe.lyndon")

def twitter_redirect(request):
    return redirect("https://twitter.com/LyndonNyachieo")

def linkedin_redirect(request):
    return redirect("https://www.linkedin.com/in/onchongalyndon")

def github_redirect(request):
    return redirect("https://github.com/Onchonga1")

def whatsapp_redirect(request):
    phone = "254798670956"
    message = "Hello Lyndon, I'm interested in your portfolio."
    whatsapp_url = f"https://wa.me/{phone}?text={message}"
    return redirect(whatsapp_url)

# Project detail page
def project_detail(request, pk):
    project = get_object_or_404(Project, pk=pk)
    context = {
        'title': project.title,
        'copyright_year': get_copyright_year(),
        'project': project,
    }
    return render(request, 'portfolio/project_detail.html', context)
