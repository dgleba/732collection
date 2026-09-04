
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
from django.views.generic.base import RedirectView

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
    
    # Redirect /favicon.ico directly to your static SVG
    path(
        'favicon.ico', 
        RedirectView.as_view(url=settings.STATIC_URL + 'favicon/favicon.svg', permanent=False)
    ),
]


# Serve media files during development
if settings.DEBUG:
    urlpatterns += static(settings.MEDIA_URL, document_root=settings.MEDIA_ROOT)

# Ensure static files are served during development
if settings.DEBUG:
    urlpatterns += static(settings.STATIC_URL, document_root=settings.STATIC_ROOT)
    

