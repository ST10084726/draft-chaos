import { useEffect, useState } from 'react';
import { Route, Routes, useLocation } from 'react-router-dom';
import { Navbar } from '@/components/Navbar';
import { subscribeMobileArenaChrome } from '@/lib/arenaChrome';
import { MessageTicker } from '@/components/MessageTicker';
import { HomePage } from '@/pages/HomePage';
import { HowToPlayPage } from '@/pages/HowToPlayPage';
import { CreateRoomPage } from '@/pages/CreateRoomPage';
import { JoinRoomPage } from '@/pages/JoinRoomPage';
import { LobbyPage } from '@/pages/LobbyPage';
import { SoloPage } from '@/pages/SoloPage';
import { RecapPage } from '@/pages/RecapPage';
import { PlaceholderPage } from '@/pages/PlaceholderPage';
import { ImageAuditPage } from '@/pages/dev/ImageAuditPage';
import { AdminImagesPage } from '@/pages/admin/AdminImagesPage';

function App() {
  const { pathname } = useLocation();
  const inRoom = pathname.startsWith('/room/');
  const isDevAudit = import.meta.env.DEV && pathname.startsWith('/dev/');
  const isImageAdmin = pathname.startsWith('/admin/images');
  const [hideGlobalNavMobileArena, setHideGlobalNavMobileArena] = useState(false);

  useEffect(() => subscribeMobileArenaChrome(setHideGlobalNavMobileArena), []);

  return (
    <div className="min-h-screen flex flex-col">
      {!isDevAudit && !isImageAdmin && (
        <div className={hideGlobalNavMobileArena ? 'max-lg:hidden' : undefined}>
          <Navbar />
        </div>
      )}
      {!inRoom && !isDevAudit && !isImageAdmin && <MessageTicker />}
      <main
        className={`flex-1 ${hideGlobalNavMobileArena ? 'max-lg:min-h-0 max-lg:overflow-hidden' : ''}`}
      >
        <Routes>
          <Route path="/" element={<HomePage />} />
          <Route path="/how-to-play" element={<HowToPlayPage />} />
          <Route path="/solo" element={<SoloPage />} />
          <Route path="/create" element={<CreateRoomPage />} />
          <Route path="/join" element={<JoinRoomPage />} />
          <Route path="/join/:code" element={<JoinRoomPage />} />
          <Route path="/room/:code" element={<LobbyPage />} />
          <Route path="/recap/:token" element={<RecapPage />} />
          {import.meta.env.DEV ? (
            <Route path="/dev/image-audit" element={<ImageAuditPage />} />
          ) : null}
          <Route path="/admin/images" element={<AdminImagesPage />} />
          <Route path="*" element={<PlaceholderPage title="404" emoji="🌀" blurb="This page drifted out of bounds." />} />
        </Routes>
      </main>
      {!inRoom && (
        <footer className="border-t border-white/5 py-8 text-center text-xs text-white/35">
          Draft Chaos — a virtual-money party game. No real money, no betting, no payouts. Just chaos.
        </footer>
      )}
    </div>
  );
}

export default App;
