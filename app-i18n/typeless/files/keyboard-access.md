# Global keyboard shortcuts on a systemd desktop

Typeless reads keyboard events from evdev for its global shortcuts. With
`USE=systemd`, an administrator can grant the desktop process read access to
one device. The service uses systemd's device policy and checks the resulting
access before starting Typeless.

1. Find the user's UID with `id -u` and the keyboard symlink under
   `/dev/input/by-id/`. Use the symlink ending in `-event-kbd`.
2. Create `/etc/systemd/system/typeless-keyboard@1000.service.d/keyboard.conf`
   as root. Substitute the user's UID and keyboard path.

   ```ini
   [Service]
   DeviceAllow=/dev/input/by-id/YOUR-KEYBOARD-event-kbd r
   ```

3. For launch from the application menu, authorize the matching user to start
   only that service. With systemd's `policykit` USE flag, an administrator can
   add the following rule to `/etc/polkit-1/rules.d/49-typeless-keyboard.rules`.
   Substitute the same UID and the user's account name.

   ```javascript
   polkit.addRule(function (action, subject) {
       if (action.id === "org.freedesktop.systemd1.manage-units" &&
           action.lookup("unit") === "typeless-keyboard@1000.service" &&
           action.lookup("verb") === "start" &&
           subject.user === "alice") {
           return polkit.Result.YES;
       }
   });
   ```

4. Run `systemctl daemon-reload` as root. Quit any existing Typeless instance
   and launch Typeless from the application menu.

For Plasma's generated `app-typeless@autostart.service`, users who enable
Typeless autostart can run
`systemctl --user edit app-typeless@autostart.service` and add this override.

```ini
[Service]
ExecStart=
ExecStart=/usr/bin/typeless
```

To restore ordinary launching, stop the service as root, remove its
`keyboard.conf` and the local authorization rule, then reload systemd.
