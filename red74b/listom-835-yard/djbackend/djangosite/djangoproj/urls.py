"""
djangoproj URL Configuration

The `urlpatterns` list routes URLs to views. For more information please see:
    https://docs.djangoproject.com/en/2.1/topics/http/urls/
Examples:
Function views
    1. Add an import:  from my_app import views
    2. Add a URL to urlpatterns:  path('', views.home, name='home')
Class-based views
    1. Add an import:  from other_app.views import Home
    2. Add a URL to urlpatterns:  path('', Home.as_view(), name='home')
Including another URLconf
    1. Import the include() function: from django.urls import include, path
    2. Add a URL to urlpatterns:  path('blog/', include('blog.urls'))
"""
from django.contrib import admin
from django.urls import path, include
from django.views.generic import TemplateView
from . import views
from django.conf import settings
from django.conf.urls.static import static

from django.contrib.auth import views as auth_views

from rest_framework_simplejwt.views import (
    TokenObtainPairView,
    TokenRefreshView,
)

# Add these lines to your main myproject/urls.py file:

from django.contrib import admin
from django.urls import path, include
from django.conf import settings
from django.conf.urls.static import static
from rest_framework.routers import DefaultRouter
from notesapp.views import MemoViewSet, PtagsViewSet

router = DefaultRouter()
router.register(r'memos', MemoViewSet)
router.register(r'tags', PtagsViewSet)



urlpatterns = [
    #path('toolbreakapp624c/', include('toolbreakapp624c.urls')),
    path('blogappm2m/', include('blogappm2m.urls')),

    path('', TemplateView.as_view(template_name='index.html'), name='index'),

    path('htmx/', views.htmx_home, name='htmx'),
    path('admin/', admin.site.urls),

    # path('', include(static(settings.MEDIA_URL, document_root = settings.MEDIA_ROOT))),

    # Built-in Auth URLs
    path('login/', auth_views.LoginView.as_view(template_name='fileedapp/login.html'), name='login'),
    path('logout/', auth_views.LogoutView.as_view(), name='logout'),
    
    # App URLs
    # path('', include('fileedapp.urls')),
    # path('', include('filebagapp.urls')),

    path('api/token/', TokenObtainPairView.as_view(), name='token_obtain_pair'),
    path('api/token/refresh/', TokenRefreshView.as_view(), name='token_refresh'),
    
    path('api/', include(router.urls)),
] + static(settings.MEDIA_URL, document_root=settings.MEDIA_ROOT)



# Serve media files during development
if settings.DEBUG:
    urlpatterns += static(settings.MEDIA_URL, document_root=settings.MEDIA_ROOT)

