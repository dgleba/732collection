import time
import random
import string
from django.shortcuts import render, redirect
from .models import CDocument
from datetime import datetime

def index(request):
    # Base URL generation strategy: epoch timestamp integer + 15 alphanumeric sequence
    #timestamp = str(int(time.time()))
    timestamp = datetime.now().strftime("%Y-%m-%d_%H.%M.%S")
    pool = string.ascii_letters + string.digits
    random_str = ''.join(random.choices(pool, k=15))
    generated_cid = f"{timestamp}_{random_str}"
    
    # Pre-populate and persist baseline document matrix
    CDocument.objects.create(cid=generated_cid)
    # return redirect('room', cid=generated_cid)
    return redirect('codicilapp:room', cid=generated_cid)

def room(request, cid):
    # Fetch existing document metadata or capture new explicit URLs on the fly
    doc, created = CDocument.objects.get_or_create(cid=cid)
    return render(
        request,
        "codicilapp/index.html",
        {
            "cid": cid,
            "ws_url": f"/ws/ed/{cid}/",
        }
    )
    
    
    # return render(request, 'codicilapp/index.html', {
        # 'cid': cid, 
        # 'content': doc.content
    # })

from django.shortcuts import render

def home(request):
    return render(request, "codicilapp/home.html")
    