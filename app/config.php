<?php
/**
 * MBP 203 - Drone Teslimat Filosu
 * Veri tabanı bağlantı ayarları.
 * Uygulama, veri tabanına ASLA doğrudan SQL göndermez;
 * yalnızca stored procedure'ları CALL ile çağırır ve
 * yetkili olduğu view'lerden okuma yapar.
 */

declare(strict_types=1);

// MAMP varsayılan ayarları (MAMP dışı kurulumda port 3306'dır)
define('DB_HOST', '127.0.0.1');
define('DB_PORT', '8889');
define('DB_NAME', 'drone_teslimat');
// 06_users.sql ile oluşturulan, sinirli yetkili kullanıcı:
define('DB_USER', 'drone_app');
define('DB_PASS', 'Drone123!');

function db(): PDO
{
    static $pdo = null;
    if ($pdo === null) {
        $dsn = 'mysql:host=' . DB_HOST . ';port=' . DB_PORT .
               ';dbname=' . DB_NAME . ';charset=utf8mb4';
        try {
            $pdo = new PDO($dsn, DB_USER, DB_PASS, [
                PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
                PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
                PDO::ATTR_EMULATE_PREPARES   => false,
            ]);
        } catch (PDOException $e) {
            http_response_code(500);
            exit('Veri tabanina baglanilamadi: MAMP MySQL calisiyor mu? (' .
                 htmlspecialchars($e->getMessage()) . ')');
        }
    }
    return $pdo;
}

/**
 * Stored procedure çağırır. İş kuralı hatalarını (SIGNAL 45000)
 * okunur mesaja çevirir.
 */
function callProc(string $sql, array $params = []): void
{
    try {
        $st = db()->prepare($sql);
        $st->execute($params);
    } catch (PDOException $e) {
        $msg = $e->errorInfo[2] ?? $e->getMessage();
        throw new RuntimeException('İşlem tamamlanamadı: ' . $msg);
    }
}

/** Parametresiz SELECT tipi prosedürü çalıştırır, satırları döner. */
function fetchProc(string $sql, array $params = []): array
{
    $st = db()->prepare($sql);
    $st->execute($params);
    return $st->fetchAll();
}

/** View'den okuma (06_users.sql ile sadece view'lere SELECT yetkisi var). */
function fetchView(string $sql, array $params = []): array
{
    return fetchProc($sql, $params);
}
