# codicilapp/urls.py
from django.urls import path
from . import views

app_name = "codicilapp"

urlpatterns = [
    path('', views.index, name='index'),
    path('c/<str:cid>/', views.room, name='room'), 
]

