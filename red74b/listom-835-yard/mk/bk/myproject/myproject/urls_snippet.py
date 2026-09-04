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
