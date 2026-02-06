/// Modelos de datos organizados por schema de Supabase.
///
/// Estructura:
/// - `common/` - Tipos base, enums compartidos
/// - `worker/` - Schema worker (usuarios internos)
/// - `clients/` - Schema clients (cuentas de clientes)
/// - `stock/` - Schema stock (inventario)
/// - `pileteria/` - Schema pileteria (piscinas, reportes)
/// - `notifications/` - Schema notifications (alertas, configs)
library;

// Common
export 'common/common.dart';

// Worker schema
export 'worker/worker.dart';

// Clients schema
export 'clients/clients.dart';

// Stock schema
export 'stock/stock.dart';

// Pileteria schema
export 'pileteria/pileteria.dart';

// Notifications schema
export 'notifications/notifications.dart';
