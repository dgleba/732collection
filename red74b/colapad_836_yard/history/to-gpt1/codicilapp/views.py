import time
import random
import string
from django.shortcuts import render, redirect
from .models import CDocument

def index(request):
    # Base URL generation strategy: epoch timestamp integer + 15 alphanumeric sequence
    timestamp = str(int(time.time()))
    pool = string.ascii_letters + string.digits
    random_str = ''.join(random.choices(pool, k=15))
    generated_cid = f"{timestamp}_{random_str}"
    
    # Pre-populate and persist baseline document matrix
    CDocument.objects.create(cid=generated_cid)
    return redirect('room', cid=generated_cid)

def room(request, cid):
    # Fetch existing document metadata or capture new explicit URLs on the fly
    doc, created = CDocument.objects.get_or_create(cid=cid)
    return render(request, 'codicilapp/index.html', {
        'cid': cid, 
        'content': doc.content
    })
