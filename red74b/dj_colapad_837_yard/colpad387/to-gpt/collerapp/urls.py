from django.urls import path
from . import views

urlpatterns = [
    path('<str:room_name>/', views.editor_room, name='editor_room'),
    path('<str:room_name>/save/', views.save_document, name='save_document'),
]
