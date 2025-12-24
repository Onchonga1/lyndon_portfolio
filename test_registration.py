import requests
import json

# Test registration with unique data
import time
timestamp = int(time.time())
test_data = {
    'username': f'testuser{timestamp}',
    'email': f'test{timestamp}@example.com',
    'password1': 'TestPass123!',
    'password2': 'TestPass123!',
    'user_type': 'visitor',
    'csrfmiddlewaretoken': 'test'  # This would need to be real
}

print(f"Test registration data:")
print(json.dumps(test_data, indent=2))
print(f"\nTry registering at: http://127.0.0.1:8080/accounts/register/")
print(f"Use username: testuser{timestamp}")
print(f"Use email: test{timestamp}@example.com")
print(f"Password: TestPass123!")
