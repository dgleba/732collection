from django.contrib import admin
from .models import CDocument
from django.utils.text import Truncator

@admin.register(CDocument)
class CDocumentAdmin(admin.ModelAdmin):
    # Fields to display in the admin change list view
    list_display = ('id','cid','content_preview', 'created_at', 'updated_at')
    
    # Fields that provide click-through access to the edit form
    list_display_links = ('cid',)
    
    # Enable quick searching via the document's unique CID
    search_fields = ('cid', 'content')
    
    # Add a sidebar filter for creation and modification timelines
    list_filter = ('created_at', 'updated_at')
    
    # Order documents by most recently updated by default
    ordering = ('-updated_at',)
    
    # Display the content field clearly in the individual document editor view
    fields = ( 'content', 'created_at', 'updated_at','id', 'cid')
    readonly_fields = ('created_at', 'updated_at', 'id', 'cid')


    def content_preview(self, obj):
        return Truncator(obj.content).chars(100)
        