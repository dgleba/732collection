from django.urls import path
from . import views

urlpatterns = [
    path('', views.index, name='index'),
    path('<str:cid>/', views.room, name='room'),
]
