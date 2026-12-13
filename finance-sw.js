self.addEventListener('push',event=>{
  let body='Confira seus vencimentos no aplicativo.';
  try{body=event.data.json().body||body}catch{}
  event.waitUntil(self.registration.showNotification('Organização Financeira',{body,tag:'finance-due'}));
});
self.addEventListener('notificationclick',event=>{
  event.notification.close();
  event.waitUntil((async()=>{
    const scope=self.registration.scope;
    const windows=await self.clients.matchAll({type:'window',includeUncontrolled:true});
    const current=windows.find(w=>w.url.startsWith(scope));
    return current?current.focus():self.clients.openWindow(scope);
  })());
});
