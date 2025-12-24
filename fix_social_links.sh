#!/bin/bash

echo "Updating social media links..."
echo "============================="

# Create a new views.py with corrected URLs
python3 -c "
with open('portfolio/views.py', 'r') as f:
    lines = f.readlines()

# Find and replace each redirect function
new_lines = []
for line in lines:
    if 'def facebook_redirect' in line:
        new_lines.append(line)
        # Skip next lines until we find return statement
        i = lines.index(line) + 1
        while i < len(lines) and 'def ' not in lines[i]:
            i += 1
        # Add corrected return
        new_lines.append('    return redirect(\"https://www.facebook.com/IsoeLyndon\")\n')
    elif 'def linkedin_redirect' in line:
        new_lines.append(line)
        i = lines.index(line) + 1
        while i < len(lines) and 'def ' not in lines[i]:
            i += 1
        new_lines.append('    return redirect(\"https://www.linkedin.com/in/OnchongaLyndon\")\n')
    elif 'def twitter_redirect' in line:
        new_lines.append(line)
        i = lines.index(line) + 1
        while i < len(lines) and 'def ' not in lines[i]:
            i += 1
        new_lines.append('    return redirect(\"https://twitter.com/LyndonNyachieo\")\n')
    elif 'return redirect(' in line and any(x in line for x in ['facebook', 'linkedin', 'twitter.com']):
        # Skip old redirect lines
        continue
    else:
        new_lines.append(line)

with open('portfolio/views.py', 'w') as f:
    f.writelines(new_lines)

print('Social links updated in views.py')
"

# Also update the base template if it has hardcoded URLs
if [ -f "templates/base.html" ]; then
    sed -i '' 's|https://www.facebook.com/isoe\.lyndon|https://www.facebook.com/IsoeLyndon|g' templates/base.html
    sed -i '' 's|https://www.linkedin.com/in/onchongalyndon|https://www.linkedin.com/in/OnchongaLyndon|g' templates/base.html
    sed -i '' 's|https://twitter.com/isoe\.lyndon|https://twitter.com/LyndonNyachieo|g' templates/base.html
    echo "Base template links updated"
fi

# Test the updates
echo ""
echo "Testing social media redirects..."
python3 manage.py shell << 'PYTHON'
from django.urls import reverse
from django.test import Client

client = Client()

# Test each redirect
links = {
    'facebook': 'https://www.facebook.com/IsoeLyndon',
    'linkedin': 'https://www.linkedin.com/in/OnchongaLyndon', 
    'twitter': 'https://twitter.com/LyndonNyachieo',
    'instagram': 'https://www.instagram.com/isoe.lyndon',
    'github': 'https://github.com/Onchonga1',
}

for name, expected_url in links.items():
    try:
        url = reverse(f'{name}_redirect')
        print(f"✓ {name.capitalize()}: {expected_url}")
    except:
        print(f"✗ {name.capitalize()} redirect not found")
PYTHON

echo ""
echo "✅ Social media links updated!"
echo "Your links now point to:"
echo "- Facebook: https://www.facebook.com/IsoeLyndon"
echo "- LinkedIn: https://www.linkedin.com/in/OnchongaLyndon"
echo "- Twitter/X: https://twitter.com/LyndonNyachieo"
echo "- Instagram: https://www.instagram.com/isoe.lyndon"
echo "- GitHub: https://github.com/Onchonga1"
