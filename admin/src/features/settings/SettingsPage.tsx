import { useState } from 'react';
import { Loaded } from '../../core/ui/Loaded';
import { ChangeSetting } from './ChangeSetting';
import { type Setting, textOf } from './setting';

export function SettingsPage() {
  return (
    <>
      <h1>Sozlamalar</h1>
      <p className="muted">
        O'zgarish darrov kuchga kiradi, serverni qayta ishga tushirish shart emas.
      </p>
      <Loaded<{ items: Setting[] }>
        path="/api/v1/admin/settings"
        render={({ items }) => <SettingTable settings={items} />}
      />
      <Loaded<{ usersToday: number }>
        path="/api/v1/admin/map-usage"
        render={({ usersToday }) => (
          <p>
            Bugun xaritani ochganlar: <strong>{usersToday}</strong>. Yandex xaritasining bepul
            chegarasi kuniga 1 000 kishi.
          </p>
        )}
      />
    </>
  );
}

function SettingTable({ settings }: { settings: Setting[] }) {
  const [changing, setChanging] = useState<Setting | null>(null);
  return (
    <>
      <table>
        <thead>
          <tr>
            <th scope="col">Sozlama</th>
            <th scope="col">Qiymati</th>
            <th scope="col">Amal</th>
          </tr>
        </thead>
        <tbody>
          {settings.map((setting) => {
            const { title, unit, effect } = textOf(setting.name);
            return (
              <tr key={setting.name}>
                <td>
                  <span className="person">
                    <strong>{title}</strong>
                    <span className="muted">{effect}</span>
                  </span>
                </td>
                <td data-title="Qiymati">
                  <span>
                    <strong>{setting.value}</strong> {unit}
                  </span>
                </td>
                <td data-title="Amal">
                  <button
                    aria-label={`${title}: o'zgartirish`}
                    onClick={() => setChanging(setting)}
                  >
                    O'zgartirish
                  </button>
                </td>
              </tr>
            );
          })}
        </tbody>
      </table>
      {changing && <ChangeSetting setting={changing} onClose={() => setChanging(null)} />}
    </>
  );
}
