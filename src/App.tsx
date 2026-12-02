import { Route, Routes, useLocation } from 'react-router-dom';
import { Navbar } from '@/components/Navbar';
import { MessageTicker } from '@/components/MessageTicker';
import { HomePage } from '@/pages/HomePage';
import { HowToPlayPage } from '@/pages/HowToPlayPage';
import { CreateRoomPage } from '@/pages/CreateRoomPage';
import { JoinRoomPage } from '@/pages/JoinRoomPage';
import { LobbyPage } from '@/pages/LobbyPage';
import { SoloPage } from '@/pages/SoloPage';
import { PlaceholderPage } from '@/pages/PlaceholderPage';

function App() {
  const { pathname } = useLocation();
  const inRoom = pathname.startsWith('/room/');

  return (
    <div className="min-h-screen flex flex-col">
      <Navbar />
      {!inRoom && <MessageTicker />}
      <main className="flex-1">
        <Routes>
          <Route path="/" element={<HomePage />} />
          <Route path="/how-to-play" element={<HowToPlayPage />} />
          <Route path="/solo" element={<SoloPage />} />
          <Route path="/create" element={<CreateRoomPage />} />
          <Route path="/join" element={<JoinRoomPage />} />
          <Route path="/join/:code" element={<JoinRoomPage />} />
          <Route path="/room/:code" element={<LobbyPage />} />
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
