#!/bin/bash

echo "Restoring your portfolio to working state..."
echo "============================================="

# 1. Restore views.py to original social media links
echo "1. Restoring original social media links in views.py..."

# First, let's check if we have a backup
if [ -f "portfolio/views.py.backup" ]; then
    echo "   Found backup: portfolio/views.py.backup"
    cp portfolio/views.py.backup portfolio/views.py
    echo "   ✅ Restored from backup"
else
    # Create views.py with original working links
    cat > portfolio/views.py << 'VIEWS'
from django.shortcuts import render, redirect, get_object_or_404
from django.contrib.auth.decorators import login_required, user_passes_test
from django.contrib import messages
from django.core.mail import send_mail
from django.conf import settings
from django.utils import timezone
from .models import Profile, Skill, Experience, Project, Document, Education, Certification, Message, Comment, VisitorLog
from .forms import ContactForm, DocumentUploadForm, CommentForm

def home(request):
    if not request.user.is_authenticated:
        VisitorLog.objects.create(
            ip_address=request.META.get('REMOTE_ADDR', ''),
            user_agent=request.META.get('HTTP_USER_AGENT', ''),
            visited_page='Home'
        )
    
    context = {
        'title': 'Home',
        'featured_projects': Project.objects.filter(featured=True)[:3],
        'skills': Skill.objects.all()[:8],
        'experiences': Experience.objects.all().order_by('-start_date')[:3],
    }
    return render(request, 'portfolio/home.html', context)

def about(request):
    context = {
        'title': 'About',
        'educations': Education.objects.all().order_by('-end_year'),
        'certifications': Certification.objects.all(),
        'skills': Skill.objects.all(),
    }
    return render(request, 'portfolio/about.html', context)

def sample_works(request):
    context = {
        'title': 'Sample Works',
        'projects': Project.objects.all().order_by('-created_at'),
    }
    return render(request, 'portfolio/sample_works.html', context)

@login_required
def dashboard(request):
    user_profile = Profile.objects.get(user=request.user)
    user_documents = Document.objects.filter(user=request.user)
    
    if user_profile.is_recruiter():
        recruiter_documents = Document.objects.filter(recruiter_accessible=True)
    else:
        recruiter_documents = None
    
    if request.method == 'POST':
        if 'document_form' in request.POST:
            doc_form = DocumentUploadForm(request.POST, request.FILES)
            if doc_form.is_valid():
                document = doc_form.save(commit=False)
                document.user = request.user
                document.save()
                messages.success(request, 'Document uploaded successfully!')
                return redirect('dashboard')
        elif 'comment_form' in request.POST:
            comment_form = CommentForm(request.POST)
            if comment_form.is_valid():
                project_id = request.POST.get('project_id')
                project = get_object_or_404(Project, id=project_id)
                comment = comment_form.save(commit=False)
                comment.project = project
                comment.user = request.user
                comment.save()
                messages.success(request, 'Comment added successfully!')
                return redirect('dashboard')
    else:
        doc_form = DocumentUploadForm()
        comment_form = CommentForm()
    
    context = {
        'title': 'Dashboard',
        'profile': user_profile,
        'documents': user_documents,
        'recruiter_documents': recruiter_documents,
        'doc_form': doc_form,
        'comment_form': comment_form,
        'projects': Project.objects.all(),
        'comments': Comment.objects.filter(user=request.user),
    }
    return render(request, 'portfolio/dashboard.html', context)

def contact(request):
    if request.method == 'POST':
        form = ContactForm(request.POST)
        if form.is_valid():
            message = form.save()
            try:
                send_mail(
                    f'New Message from {message.name}',
                    f'Name: {message.name}\nEmail: {message.email}\nPhone: {message.phone}\nSubject: {message.subject}\n\nMessage:\n{message.message}',
                    settings.DEFAULT_FROM_EMAIL,
                    ['isoelyndon@gmail.com'],
                    fail_silently=True,
                )
            except:
                pass
            messages.success(request, 'Thank you for your message!')
            return redirect('contact')
    else:
        form = ContactForm()
    
    context = {
        'title': 'Contact',
        'form': form,
    }
    return render(request, 'portfolio/contact.html', context)

# SOCIAL MEDIA LINKS - ORIGINAL WORKING VERSION
def whatsapp_redirect(request):
    phone = "254798670956"
    message = "Hello Lyndon, I'm interested in your portfolio."
    whatsapp_url = f"https://wa.me/{phone}?text={message}"
    return redirect(whatsapp_url)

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

# Other functions that were working
def project_detail(request, project_id):
    project = get_object_or_404(Project, id=project_id)
    comments = project.comments.filter(approved=True)
    context = {
        'title': project.title,
        'project': project,
        'comments': comments,
    }
    return render(request, 'portfolio/project_detail.html', context)

@login_required
def upload_document(request):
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
        'title': 'Upload Document',
        'form': form,
    }
    return render(request, 'portfolio/upload_document.html', context)

@login_required
def delete_document(request, document_id):
    document = get_object_or_404(Document, id=document_id, user=request.user)
    if request.method == 'POST':
        document.delete()
        messages.success(request, 'Document deleted successfully!')
    return redirect('dashboard')
VIEWS
    echo "   ✅ Created original views.py"
fi

# 2. Fix urls.py if needed
echo ""
echo "2. Checking urls.py..."
if grep -q "update_profile" portfolio/urls.py; then
    # Comment out or fix update_profile if it's causing issues
    sed -i '' 's/path(.update-profile./# &/' portfolio/urls.py
    echo "   ✅ Fixed update_profile URL"
fi

# 3. Test the Python syntax
echo ""
echo "3. Testing Python syntax..."
python3 -c "
try:
    import portfolio.views
    from portfolio.views import facebook_redirect, instagram_redirect
    print('✅ SUCCESS: Python syntax is correct!')
    print('   Facebook URL:', facebook_redirect(None).url)
    print('   Instagram URL:', instagram_redirect(None).url)
except Exception as e:
    print(f'❌ ERROR: {e}')
    import traceback
    traceback.print_exc()
"

echo ""
echo "✅ Restore complete!"
echo "Start your server: python manage.py runserver"
