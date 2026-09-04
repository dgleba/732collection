<template>
  <div ref="editorContainer" class="npp-editor"></div>
</template>

<script setup>
import { ref, onMounted, onBeforeUnmount, watch } from 'vue';
import { EditorState } from '@codemirror/state';
import { EditorView, keymap, lineNumbers } from '@codemirror/view';
import { markdown } from '@codemirror/lang-markdown';
import { defaultKeymap, history, historyKeymap, indentWithTab } from '@codemirror/commands';

const props = defineProps({
  modelValue: { type: String, default: '' }
});
const emit = defineEmits(['update:modelValue']);

const editorContainer = ref(null);
let view = null;

const nppKeybindings = [
  { key: 'Ctrl-d', run: (view) => { 
    const { state } = view;
    const line = state.doc.lineAt(state.selection.main.head);
    view.dispatch({
      changes: { from: line.end, insert: '\n' + line.text },
      selection: { anchor: state.selection.main.head + line.text.length + 1 }
    });
    return true;
  }},
  { key: 'Ctrl-l', run: (view) => {
    const { state } = view;
    const line = state.doc.lineAt(state.selection.main.head);
    view.dispatch({
      changes: { from: line.from, to: Math.min(line.to + 1, state.doc.length) }
    });
    return true;
  }},
  indentWithTab
];

onMounted(() => {
  const startState = EditorState.create({
    doc: props.modelValue,
    extensions: [
      lineNumbers(),
      history(),
      markdown(),
      keymap.of([...nppKeybindings, ...defaultKeymap, ...historyKeymap]),
      EditorView.updateListener.of((update) => {
        if (update.docChanged) {
          emit('update:modelValue', update.state.doc.toString());
        }
      }),
    ],
  });

  view = new EditorView({
    state: startState,
    parent: editorContainer.value,
  });
});

watch(() => props.modelValue, (newVal) => {
  if (view && newVal !== view.state.doc.toString()) {
    view.dispatch({
      changes: { from: 0, to: view.state.doc.length, insert: newVal }
    });
  }
});

onBeforeUnmount(() => {
  if (view) view.destroy();
});
</script>

<style scoped>
.npp-editor {
  border: 1px solid #ccc;
  border-radius: 4px;
  font-family: 'Courier New', Courier, monospace;
  min-height: 150px;
  background: #fff;
}
:deep(.cm-editor) {
  height: 200px;
}
</style>
