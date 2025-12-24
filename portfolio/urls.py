from django.urls import path
from . import views

urlpatterns = [
    # Basic pages
    path('', views.home, name='home'),
    path('about/', views.about, name='about'),
    path('sample-works/', views.sample_works, name='sample_works'),
    path('contact/', views.contact, name='contact'),
    
    # Dashboard and CRUD
    path('dashboard/', views.dashboard, name='dashboard'),
    path('delete-document/<int:document_id>/', views.delete_document, name='delete_document'),
    path('update-profile/', views.update_profile, name='update_profile'),
    
    # Project detail - ADDED THIS LINE
    path('projects/<int:pk>/', views.project_detail, name='project_detail'),
    
    # Social media
    path('whatsapp/', views.whatsapp_redirect, name='whatsapp_redirect'),
    path('facebook/', views.facebook_redirect, name='facebook_redirect'),
    path('instagram/', views.instagram_redirect, name='instagram_redirect'),
    path('twitter/', views.twitter_redirect, name='twitter_redirect'),
    path('linkedin/', views.linkedin_redirect, name='linkedin_redirect'),
    path('github/', views.github_redirect, name='github_redirect'),
]
