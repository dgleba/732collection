# Add these lines to your main myproject/settings.py file:

import os

INSTALLED_APPS = [
    # ... standard apps ...
    'rest_framework',
    'rest_framework_api_key',
    'notes',
]

REST_FRAMEWORK = {
    'DEFAULT_PERMISSION_CLASSES': [
        'rest_framework_api_key.permissions.HasAPIKey',
    ]
}

MEDIA_ROOT = os.path.join(BASE_DIR, 'media')
MEDIA_URL = '/media/'
