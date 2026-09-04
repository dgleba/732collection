#!/bin/bash

# Exit immediately if a command exits with a non-zero status
set -e

echo "🚀 Starting Django Notes App setup..."

# 1. Create a dummy project structure if you don't have one
# (If running inside an existing project, you can comment these out)
mkdir -p myproject/myproject
mkdir -p myproject/notes/templates

cd myproject

# 2. Create requirements.txt
echo "📦 Writing requirements.txt..."
cat << 'EOF' > requirements.txt
django
djangorestframework
djangorestframework-api-key
EOF

# 3. Create notes/models.py
echo "📝 Writing notes/models.py..."
cat << 'EOF' > notes/models.py
from django.db import models

class Ptags(models.Model):
    name = models.CharField(max_length=255, unique=True)
    created_at = models.DateTimeField(auto_now_add=True, editable=False)
    updated_at = models.DateTimeField(auto_now=True, editable=False)

    def __str__(self):
        return self.name
    
    class Meta:
        verbose_name = "Tag"
        verbose_name_plural = "Tags"


class Memo(models.Model):
    body = models.TextField(blank=True, null=True)
    tags = models.ManyToManyField(Ptags, blank=True, related_name="memos")
    created_at = models.DateTimeField(auto_now_add=True, editable=False)
    updated_at = models.DateTimeField(auto_now=True, editable=False)

    def __str__(self):
        return f"Memo {self.id}: {self.body[:30] if self.body else 'Empty'}"


class MemoAttachment(models.Model):
    memo = models.ForeignKey(Memo, on_delete=models.CASCADE, related_name="attachments")
    file = models.FileField(upload_to="memo_attachments/%Y/%m/%d/")
    uploaded_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return self.file.name.split('/')[-1]
EOF

# 4. Create notes/serializers.py
echo "🧪 Writing notes/serializers.py..."
cat << 'EOF' > notes/serializers.py
from rest_framework import serializers
from .models import Memo, Ptags, MemoAttachment

class PtagsSerializer(serializers.ModelSerializer):
    class Meta:
        model = Ptags
        fields = '__all__'

class MemoAttachmentSerializer(serializers.ModelSerializer):
    class Meta:
        model = MemoAttachment
        fields = '__all__'

class MemoSerializer(serializers.ModelSerializer):
    attachments = MemoAttachmentSerializer(many=True, read_only=True)
    
    class Meta:
        model = Memo
        fields = ['id', 'body', 'tags', 'attachments', 'created_at', 'updated_at']
EOF

# 5. Create notes/views.py
echo "👁️ Writing notes/views.py..."
cat << 'EOF' > notes/views.py
from rest_framework import viewsets
from rest_framework_api_key.permissions import HasAPIKey
from .models import Memo, Ptags
from .serializers import MemoSerializer, PtagsSerializer

class MemoViewSet(viewsets.ModelViewSet):
    queryset = Memo.objects.all()
    serializer_class = MemoSerializer
    permission_classes = [HasAPIKey]

class PtagsViewSet(viewsets.ModelViewSet):
    queryset = Ptags.objects.all()
    serializer_class = PtagsSerializer
    permission_classes = [HasAPIKey]
EOF

# 6. Create notes/admin.py
echo "🛠️ Writing notes/admin.py..."
cat << 'EOF' > notes/admin.py
from django.contrib import admin
from .models import Ptags, Memo, MemoAttachment

class MemoAttachmentInline(admin.TabularInline):
    model = MemoAttachment
    extra = 1
    fields = ('file', 'uploaded_at')
    readonly_fields = ('uploaded_at',)

@admin.register(Memo)
class MemoAdmin(admin.ModelAdmin):
    list_display = ('id', 'short_body', 'created_at', 'updated_at')
    list_filter = ('created_at', 'tags')
    search_fields = ('body',)
    filter_horizontal = ('tags',)
    inlines = [MemoAttachmentInline]

    def short_body(self, obj):
        if obj.body:
            return obj.body if len(obj.body) < 50 else f"{obj.body[:50]}..."
        return "No content"
    short_body.short_description = 'Body'

@admin.register(Ptags)
class PtagsAdmin(admin.ModelAdmin):
    list_display = ('name', 'created_at', 'updated_at')
    search_fields = ('name',)
EOF

# 7. Create app-specific snippets for reference setup
echo "📋 Writing snippets for main project configuration..."
cat << 'EOF' > myproject/settings_snippet.py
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
EOF

cat << 'EOF' > myproject/urls_snippet.py
# Add these lines to your main myproject/urls.py file:

from django.contrib import admin
from django.urls import path, include
from django.conf import settings
from django.conf.urls.static import static
from rest_framework.routers import DefaultRouter
from notes.views import MemoViewSet, PtagsViewSet

router = DefaultRouter()
router.register(r'memos', MemoViewSet)
router.register(r'tags', PtagsViewSet)

urlpatterns = [
    path('admin/', admin.site.urls),
    path('api/', include(router.urls)),
] + static(settings.MEDIA_URL, document_root=settings.MEDIA_ROOT)
EOF

echo "✅ All files written successfully to disk inside the '$(pwd)' directory!"
echo "👉 Check 'myproject/settings_snippet.py' and 'myproject/urls_snippet.py' to merge configurations into your core settings."

