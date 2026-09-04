from django.urls import path, include
from django.contrib import admin
from django.urls import path, include
from django.views.generic import TemplateView
from django.contrib.auth import views as auth_views
from codicilapp.views import home


urlpatterns = [
    path('', home, name='home'),
    path('admin/', admin.site.urls),
    
    path('ed/', include('codicilapp.urls')),
]

