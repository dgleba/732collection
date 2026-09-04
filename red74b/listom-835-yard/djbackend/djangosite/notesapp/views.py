from rest_framework import viewsets
from rest_framework_api_key.permissions import HasAPIKey
from .models import Memo, Ptags
from .serializers import MemoSerializer, PtagsSerializer

class MemoViewSet(viewsets.ModelViewSet):
    queryset = Memo.objects.all()
    serializer_class = MemoSerializer
    permission_classes = [HasAPIKey]

class PtagsViewSet(viewsets.ModelViewSet):
    queryset = Ptags.objects.all()
    serializer_class = PtagsSerializer
    permission_classes = [HasAPIKey]
