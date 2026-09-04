from django.contrib import admin
from .models import SharedDocument

@admin.register(SharedDocument)
class SharedDocumentAdmin(admin.ModelAdmin):
    # Columns to display in the admin change list view
    list_display = ('room_name', 'updated_at')
    
    # Enable a search bar targeting specific room names
    search_fields = ('room_name',)
    
    # Prevent manual tampering of the auto-updated timestamp in the detail view
    readonly_fields = ('updated_at',)
