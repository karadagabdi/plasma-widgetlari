"""Only one copy runs; later launches hand their arguments to it."""
import getpass
import json

from PySide6.QtCore import QObject, Signal
from PySide6.QtNetwork import QLocalServer, QLocalSocket


def instance_key(app_id: str) -> str:
    try:
        user = getpass.getuser()
    except Exception:
        user = "user"
    return f"{app_id}-{user}"


class SingleInstance(QObject):
    received = Signal(list)

    def __init__(self, key: str, parent=None):
        super().__init__(parent)
        self._key = key
        self._server: QLocalServer | None = None
        self._socks: dict[QLocalSocket, bytes] = {}

    def is_primary(self) -> bool:
        probe = QLocalSocket()
        probe.connectToServer(self._key)
        if probe.waitForConnected(300):
            probe.disconnectFromServer()
            return False
        QLocalServer.removeServer(self._key)      # stale socket after a crash
        self._server = QLocalServer(self)
        self._server.setSocketOptions(QLocalServer.UserAccessOption)
        if not self._server.listen(self._key):
            return False
        self._server.newConnection.connect(self._accept)
        return True

    def _accept(self) -> None:
        while self._server.hasPendingConnections():
            sock = self._server.nextPendingConnection()
            self._socks[sock] = b""
            sock.readyRead.connect(self._read)
            sock.disconnected.connect(self._closed)

    def _read(self) -> None:
        sock = self.sender()
        if sock in self._socks:
            self._socks[sock] += bytes(sock.readAll())

    def _closed(self) -> None:
        sock = self.sender()
        data = self._socks.pop(sock, b"") + bytes(sock.readAll())
        for line in data.decode("utf-8", "replace").splitlines():
            try:
                args = json.loads(line)
            except ValueError:
                continue
            if isinstance(args, list):
                self.received.emit([str(a) for a in args])

    def send(self, args: list[str]) -> bool:
        sock = QLocalSocket()
        sock.connectToServer(self._key)
        if not sock.waitForConnected(1000):
            return False
        sock.write((json.dumps(args) + "\n").encode())
        ok = sock.waitForBytesWritten(1000)
        sock.disconnectFromServer()
        return ok
