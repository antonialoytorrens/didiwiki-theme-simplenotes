/* Focus the editor and scroll to the end, so you can start typing straight
 * away when you open a note. Lifted out of the stock EditForm.htm, which had
 * it inline; the theme keeps all its JS in files like this one.
 */
const form = document.forms.editform;
if (form?.wikitext) {
  form.wikitext.focus();
  form.wikitext.scrollTop = form.wikitext.scrollHeight;

  // Ctrl+Enter saves, same as clicking the Save button.
  form.wikitext.addEventListener('keydown', (event) => {
    if (event.ctrlKey && event.key === 'Enter') {
      event.preventDefault();
      form.requestSubmit(form.save);
    }
  });
}
