#!/bin/bash

echo "Fixing indentation error in views.py..."
echo "========================================"

# Read the file and fix the specific error
python3 << 'PYTHON'
with open('portfolio/views.py', 'r') as f:
    content = f.read()

# The error is: "expected an indented block after 'else' statement on line 52"
# This means line 52 has "else:" and line 53 starts with "def facebook_redirect"
# We need to either:
# 1. Remove the "else:" if it's not needed
# 2. Or fix the indentation

# Split into lines
lines = content.split('\n')

# Find line 52 (index 51 in 0-based)
if len(lines) > 51:
    print(f"Line 52 (index 51): '{lines[51]}'")
    print(f"Line 53 (index 52): '{lines[52]}'")
    
    # Check if line 52 is "else:" and line 53 starts with "def"
    if lines[51].strip() == 'else:' and lines[52].strip().startswith('def '):
        print("Found the error: 'else:' followed by function definition")
        print("Solution: Removing the orphaned 'else:' statement")
        
        # Remove the "else:" line
        lines.pop(51)
        
        # Write back
        with open('portfolio/views.py', 'w') as f:
            f.write('\n'.join(lines))
        print("✅ Fixed! Removed orphaned 'else:' statement")
    else:
        print("Different error pattern detected. Trying general fix...")
        
        # General fix: remove any empty control statements
        new_lines = []
        for i, line in enumerate(lines):
            stripped = line.strip()
            # Skip empty else/if statements
            if stripped in ['else:', 'if False:', 'if True:'] and i+1 < len(lines):
                next_stripped = lines[i+1].strip()
                if next_stripped.startswith('def ') or next_stripped.startswith('class '):
                    print(f"Skipping orphaned control statement: {stripped}")
                    continue
            new_lines.append(line)
        
        with open('portfolio/views.py', 'w') as f:
            f.write('\n'.join(new_lines))
        print("✅ Applied general fix")

PYTHON

echo ""
echo "Testing the fix..."
python3 -c "from portfolio.views import facebook_redirect; print('✅ facebook_redirect imports successfully')" 2>/dev/null || echo "❌ Still has errors"
