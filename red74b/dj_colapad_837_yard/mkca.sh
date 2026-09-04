#!/bin/bash
set -vx

# . ~/venv/bin/activate

# 1. Initialize environment and structure
mkdir -p dj_colapad_837_yard/djcolpad
cd dj_colapad_837_yard/djcolpad

# 2. Run the requested framework generation commands
django-admin startproject djangoproj .
python manage.py startapp collerapp

# 3. Create necessary sub-directories
mkdir -p collerapp/templates/collerapp

# 4. Write collerapp/models.py
cat << 'EOF' > collerapp/models.py
from django.db import models

class SharedDocument(models.Model):
    room_name = models.CharField(max_length=255, unique=True)
    content = models.TextField(blank=True, default="")
    updated_at = models.DateTimeField(auto_now=True)

    def __str__(self):
        return f"{self.room_name} - Last updated: {self.updated_at}"
EOF

# 5. Write collerapp/views.py (Includes Room initialization and automated JSON Save view)
cat << 'EOF' > collerapp/views.py
import json
from django.shortcuts import render
from django.http import JsonResponse
from django.views.decorators.csrf import csrf_exempt
from .models import SharedDocument

def editor_room(request, room_name):
    # Fetch existing document metadata/content or instantiate a new one dynamically
    doc, created = SharedDocument.objects.get_or_create(room_name=room_name)
    return render(request, 'collerapp/editor.html', {
        'room_name': room_name,
        'initial_content': doc.content
    })

@csrf_exempt
def save_document(request, room_name):
    if request.method == 'POST':
        try:
            data = json.loads(request.body)
            doc = SharedDocument.objects.get(room_name=room_name)
            doc.content = data.get('content', '')
            doc.save()
            return JsonResponse({'status': 'success'})
        except SharedDocument.DoesNotExist:
            return JsonResponse({'status': 'error', 'message': 'Document not found'}, status=404)
        except Exception as e:
            return JsonResponse({'status': 'error', 'message': str(e)}, status=400)
    return JsonResponse({'status': 'error', 'message': 'Invalid HTTP method'}, status=405)
EOF

# 6. Write collerapp/urls.py
cat << 'EOF' > collerapp/urls.py
from django.urls import path
from . import views

urlpatterns = [
    path('<str:room_name>/', views.editor_room, name='editor_room'),
    path('<str:room_name>/save/', views.save_document, name='save_document'),
]
EOF

# 7. Write collerapp/routing.py
cat << 'EOF' > collerapp/routing.py
from django.urls import re_path
from . import consumers

websocket_urlpatterns = [
    re_path(r'^ws/collab/(?P<room_name>\w+)/$', consumers.CollabConsumer.as_asgi()),
]
EOF

# 8. Write collerapp/consumers.py
cat << 'EOF' > collerapp/consumers.py
from channels.generic.websocket import AsyncWebsocketConsumer

class CollabConsumer(AsyncWebsocketConsumer):
    async def connect(self):
        self.room_name = self.scope['url_route']['kwargs']['room_name']
        self.room_group_name = f'collab_{self.room_name}'

        await self.channel_layer.group_add(
            self.room_group_name,
            self.channel_name
        )
        await self.accept()

    async def disconnect(self, close_code):
        await self.channel_layer.group_discard(
            self.room_group_name,
            self.channel_name
        )

    async def receive(self, text_data=None, bytes_data=None):
        if bytes_data:
            await self.channel_layer.group_send(
                self.room_group_name,
                {
                    'type': 'forward_binary',
                    'bytes_data': bytes_data,
                    'sender_channel_name': self.channel_name
                }
            )

    async def forward_binary(self, event):
        bytes_data = event['bytes_data']
        sender = event['sender_channel_name']

        if self.channel_name != sender:
            await self.send(bytes_data=bytes_data)
EOF

# 9. Write djangoproj/settings.py
cat << 'EOF' > djangoproj/settings.py
import os
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent.parent

SECRET_KEY = 'django-insecure-collab-key-change-this-in-production'
DEBUG = True
ALLOWED_HOSTS = ['*']

INSTALLED_APPS = [
    'daphne',
    'django.contrib.admin',
    'django.contrib.auth',
    'django.contrib.contenttypes',
    'django.contrib.sessions',
    'django.contrib.messages',
    'django.contrib.staticfiles',
    'collerapp',
]

MIDDLEWARE = [
    'django.middleware.security.SecurityMiddleware',
    'django.contrib.sessions.middleware.SessionMiddleware',
    'django.middleware.common.CommonMiddleware',
    'django.middleware.csrf.CsrfViewMiddleware',
    'django.contrib.auth.middleware.AuthenticationMiddleware',
    'django.contrib.messages.middleware.MessageMiddleware',
    'django.middleware.clickjacking.XFrameOptionsMiddleware',
]

ROOT_URLCONF = 'djangoproj.urls'

TEMPLATES = [
    {
        'BACKEND': 'django.template.backends.django.DjangoTemplates',
        'DIRS': [],
        'APP_DIRS': True,
        'OPTIONS': {
            'context_processors': [
                'django.template.context_processors.debug',
                'django.template.context_processors.request',
                'django.contrib.auth.context_processors.auth',
                'django.contrib.messages.context_processors.messages',
            ],
        },
    },
]

WSGI_APPLICATION = 'djangoproj.wsgi.application'
ASGI_APPLICATION = 'djangoproj.asgi.application'

CHANNEL_LAYERS = {
    'default': {
        'BACKEND': 'channels.layers.InMemoryChannelLayer',
    },
}

DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.sqlite3',
        'NAME': BASE_DIR / 'db.sqlite3',
    }
}

STATIC_URL = 'static/'
DEFAULT_AUTO_FIELD = 'django.db.models.BigAutoField'
EOF

# 10. Write djangoproj/urls.py
cat << 'EOF' > djangoproj/urls.py
from django.contrib import admin
from django.urls import path, include

urlpatterns = [
    path('admin/', admin.site.urls),
    path('collab/', include('collerapp.urls')),
]
EOF

# 11. Write djangoproj/asgi.py
cat << 'EOF' > djangoproj/asgi.py
import os
from django.core.asgi import get_asgi_application
from channels.routing import ProtocolTypeRouter, URLRouter
from channels.auth import AuthMiddlewareStack
import collerapp.routing

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'djangoproj.settings')

application = ProtocolTypeRouter({
    "http": get_asgi_application(),
    "websocket": AuthMiddlewareStack(
        URLRouter(
            collerapp.routing.websocket_urlpatterns
        )
    ),
})
EOF

# 12. Write collerapp/templates/collerapp/editor.html (With Debounced Persistence Scripting)
cat << 'EOF' > collerapp/templates/collerapp/editor.html
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Collaborative Workspace: {{ room_name }}</title>
    <style>
        body, html {
            margin: 0; padding: 0;
            width: 100%; height: 100%;
            overflow: hidden; background-color: #1e1e1e;
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
        }
        #header {
            height: 40px; background: #2d2d2d; color: #fff;
            display: flex; align-items: center; justify-content: space-between;
            padding: 0 20px; font-size: 14px; border-bottom: 1px solid #3c3c3c;
        }
        #status {
            font-size: 12px; color: #8a8a8a;
        }
        #editor {
            width: 100vw; height: calc(100vh - 40px);
        }
    </style>
</head>
<body>

    <div id="header">
        <div>Room: <strong>{{ room_name }}</strong></div>
        <div id="status">All changes saved to database</div>
    </div>
    <div id="editor"></div>

    <script src="https://cdnjs.cloudflare.com/ajax/libs/monaco-editor/0.45.0/min/vs/loader.js"></script>
    <script>
        require.config({ paths: { vs: 'https://cdnjs.cloudflare.com/ajax/libs/monaco-editor/0.45.0/min/vs' } });
        window.monacoReady = new Promise(resolve => {
            require(['vs/editor/editor.main'], function () { resolve(monaco); });
        });
    </script>

    <script type="module">
        import * as Y from 'https://esm.sh/yjs@13.6.10';
        import { WebsocketProvider } from 'https://esm.sh/y-websocket@1.5.4';
        import { MonacoBinding } from 'https://esm.sh/y-monaco@0.1.4';

        async function init() {
            const monaco = await window.monacoReady;
            const statusEl = document.getElementById('status');
            const roomName = "{{ room_name }}";
            
            // 1. Initialize Monaco Engine with initial DB text content context
            const editor = monaco.editor.create(document.getElementById('editor'), {
                value: `{{ initial_content|escapejs }}`,
                language: 'javascript',
                theme: 'vs-dark',
                automaticLayout: true
            });

            // 2. Set up CRDT Shared Document Context
            const doc = new Y.Doc();
            const wsProtocol = window.location.protocol === 'https:' ? 'wss:' : 'ws:';
            const wsUrl = `${wsProtocol}//${window.location.host}/ws/collab`;
            const provider = new WebsocketProvider(wsUrl, roomName, doc);
            
            const type = doc.getText('monaco');
            const binding = new MonacoBinding(type, editor.getModel(), new Set([editor]), provider.awareness);

            // 3. Debounced Database Synchronization Engine
            let saveTimeout = null;
            editor.onDidChangeModelContent(() => {
                statusEl.innerText = "Typing...";
                statusEl.style.color = "#e1b12c";

                clearTimeout(saveTimeout);
                saveTimeout = setTimeout(() => {
                    statusEl.innerText = "Saving to DB...";
                    statusEl.style.color = "#00a8ff";

                    fetch(`/collab/${roomName}/save/`, {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/json' },
                        body: JSON.stringify({ content: editor.getValue() })
                    })
                    .then(res => {
                        if (res.ok) {
                            statusEl.innerText = "All changes saved to database";
                            statusEl.style.color = "#4cd137";
                        } else {
                            statusEl.innerText = "Save error!";
                            statusEl.style.color = "#e84118";
                        }
                    })
                    .catch(() => {
                        statusEl.innerText = "Connection lost - Save failed";
                        statusEl.style.color = "#e84118";
                    });
                }, 1500); // Trigger save after 1.5 seconds of keystroke silence
            });
        }
        init();
    </script>
</body>
</html>
EOF

# 13. Execute system database migrations to activate models
python manage.py makemigrations collerapp
python manage.py migrate


