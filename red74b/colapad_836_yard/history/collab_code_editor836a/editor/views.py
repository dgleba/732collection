from django.shortcuts import render

def index(request):
    return render(request, 'editor/index.html', {'room_name': 'main_room'})

def room(request, room_name):
    return render(request, 'editor/index.html', {'room_name': room_name})
