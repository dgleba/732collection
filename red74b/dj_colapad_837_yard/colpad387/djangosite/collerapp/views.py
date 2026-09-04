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
