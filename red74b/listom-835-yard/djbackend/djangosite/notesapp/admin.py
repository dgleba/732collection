from django.contrib import admin
from .models import Ptags, Memo, MemoAttachment

class MemoAttachmentInline(admin.TabularInline):
    model = MemoAttachment
    extra = 1
    fields = ('file', 'uploaded_at')
    readonly_fields = ('uploaded_at',)

@admin.register(Memo)
class MemoAdmin(admin.ModelAdmin):
    list_display = ('id', 'short_body', 'created_at', 'updated_at')
    list_filter = ('created_at', 'tags')
    search_fields = ('body',)
    filter_horizontal = ('tags',)
    inlines = [MemoAttachmentInline]

    def short_body(self, obj):
        if obj.body:
            return obj.body if len(obj.body) < 50 else f"{obj.body[:50]}..."
        return "No content"
    short_body.short_description = 'Body'

@admin.register(Ptags)
class PtagsAdmin(admin.ModelAdmin):
    list_display = ('name', 'created_at', 'updated_at')
    search_fields = ('name',)
