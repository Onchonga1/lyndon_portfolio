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
