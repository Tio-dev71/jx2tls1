#!/bin/bash
# ==============================================================================
# JX2 EVOLUTION STUDIO — LOCAL OFFLINE SERVER RUNNER (64-BIT & MULTIARCH)
# Sequential startup script for JX2 Kingsoft Architecture
# ==============================================================================

set -e

echo "======================================================================"
echo "[JX2-INIT] 1. Khởi động dịch vụ cơ sở dữ liệu MariaDB..."
echo "======================================================================"
if [ ! -d "/var/lib/mysql/mysql" ]; then
    echo "[JX2-INIT] Khởi tạo system database cho MariaDB..."
    mariadb-install-db --user=mysql --datadir=/var/lib/mysql || mysql_install_db --user=mysql --datadir=/var/lib/mysql
fi
service mariadb start || service mysql start

echo "[JX2-INIT] Cấu hình quyền và nạp CSDL ban đầu..."
mysql -u root -e "GRANT ALL PRIVILEGES ON *.* TO 'root'@'%' IDENTIFIED BY '123456' WITH GRANT OPTION; GRANT ALL PRIVILEGES ON *.* TO 'root'@'127.0.0.1' IDENTIFIED BY '123456' WITH GRANT OPTION; GRANT ALL PRIVILEGES ON *.* TO 'root'@'localhost' IDENTIFIED BY '123456' WITH GRANT OPTION; FLUSH PRIVILEGES;" || true

if [ -f "/server/db/init.sql" ]; then
    echo "[JX2-INIT] Nạp init.sql (paysys, jx2ib_database)..."
    mysql -u root -p123456 < /server/db/init.sql || mysql -u root < /server/db/init.sql || true
fi

# Tạo vùng runtime có quyền ghi đầy đủ để daemon tạo logs và file PID
mkdir -p /server/runtime/Goddess /server/runtime/Bishop /server/runtime/Relay /server/runtime/GameServer /server/logs

echo "======================================================================"
echo "[JX2-INIT] 2. Khởi động Data Daemon (KG_GoddessD)..."
echo "======================================================================"
cd /server/runtime/Goddess
cp /server/bin/KG_GoddessD ./KG_GoddessD
cp /server/config/KG_Goddess.ini ./KG_Goddess.ini
cp /server/gw/Goddess/KG_* ./ 2>/dev/null || true
mkdir -p ./logs
chmod +x ./KG_GoddessD
./KG_GoddessD &
sleep 3
echo "[JX2-INIT] Kiểm tra cổng Goddess 5001:"
netstat -tlpn | grep 5001 || echo "[WARN] Goddess chưa lắng nghe trên 5001"

echo "======================================================================"
echo "[JX2-INIT] 3. Khởi động Gateway / Auth Daemon (KG_BishopD)..."
echo "======================================================================"
cd /server/runtime/Bishop
cp /server/bin/KG_BishopD ./KG_BishopD
cp /server/config/bishop.ini ./bishop.ini
if [ -d "/server/gw/Bishop/settings" ]; then
    cp -r /server/gw/Bishop/settings ./settings
fi
mkdir -p ./logs
chmod +x ./KG_BishopD
./KG_BishopD &
sleep 3
echo "[JX2-INIT] Kiểm tra cổng Bishop 5632:"
netstat -tlpn | grep 5632 || echo "[WARN] Bishop chưa lắng nghe trên 5632"

echo "======================================================================"
echo "[JX2-INIT] 4. Khởi động World Router Daemon (SO2RelayD)..."
echo "======================================================================"
cd /server/runtime/Relay
cp /server/bin/SO2RelayD ./SO2RelayD
cp /server/config/relay.ini ./relay.ini
cp /server/gw/Relay/Relay*.ini ./ 2>/dev/null || true
cp /server/gw/Relay/Tong*.ini ./ 2>/dev/null || true
if [ -d "/server/gw/Relay/settings" ]; then
    cp -r /server/gw/Relay/settings ./settings
fi
mkdir -p ./logs
chmod +x ./SO2RelayD
./SO2RelayD &
sleep 5
echo "[JX2-INIT] Kiểm tra cổng Relay 5003:"
netstat -tlpn | grep 5003 || echo "[WARN] Relay chưa lắng nghe trên 5003"

echo "======================================================================"
echo "[JX2-INIT] 5. Khởi động GameServer Daemon (SO2GameSvrD)..."
echo "======================================================================"
cd /server/runtime/GameServer
cp /server/bin/SO2GameSvrD ./SO2GameSvrD
cp /server/config/servercfg.ini ./servercfg.ini
cp /server/gs/server_package.ini ./server_package.ini

# Symlink các thư mục tài nguyên từ GameServer
ln -sfn /server/gs/data ./data
ln -sfn /server/gs/settings ./settings
ln -sfn /server/gs/script ./script
ln -sfn /server/gs/maps ./maps
mkdir -p ./logs
chmod +x ./SO2GameSvrD

echo "[JX2-INIT] Bắt đầu nạp map và khởi động SO2GameSvrD 6660..."
./SO2GameSvrD 6660 > /server/logs/gamesvr.log 2>&1 &
GS_PID=$!
echo "[JX2-INIT] SO2GameSvrD PID=$GS_PID đã khởi chạy."

sleep 8

echo "======================================================================"
echo "[JX2-INIT] TRẠNG THÁI TIẾN TRÌNH & CỔNG MẠNG HIỆN TẠI:"
echo "======================================================================"
ps aux | grep -E "Goddess|Bishop|Relay|GameSvr|mysql" | grep -v grep
netstat -tlpn

echo "======================================================================"
echo "[JX2-INIT] LOG MÁY CHỦ GAMESERVER (/server/logs/gamesvr.log):"
echo "======================================================================"
head -n 40 /server/logs/gamesvr.log || true

# Theo dõi trực tiếp log của GameServer
exec tail -f /server/logs/gamesvr.log
