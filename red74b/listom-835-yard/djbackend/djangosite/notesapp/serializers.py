from rest_framework import serializers
from .models import Memo, Ptags, MemoAttachment

class PtagsSerializer(serializers.ModelSerializer):
    class Meta:
        model = Ptags
        fields = '__all__'

class MemoAttachmentSerializer(serializers.ModelSerializer):
    class Meta:
        model = MemoAttachment
        fields = '__all__'

class MemoSerializer(serializers.ModelSerializer):
    attachments = MemoAttachmentSerializer(many=True, read_only=True)
    
    class Meta:
        model = Memo
        fields = ['id', 'body', 'tags', 'attachments', 'created_at', 'updated_at']
