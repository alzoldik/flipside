import 'package:flipside/core/solid/prop.dart';
import 'package:flipside/features/onboarding/presentation/worlds/growth_world.dart';
import 'package:flipside/features/onboarding/presentation/worlds/jar_world.dart';
import 'package:flipside/features/onboarding/presentation/worlds/vault_world.dart';

/// The size of the phone that the worlds stand on. The middle is 0,0: x goes
/// from -50 to 50 along the short side, and y from -100 to 100.
const trayWidth = 100.0;
const trayLength = 208.0;
const trayHeight = 9.0;
const trayRim = 4.5;
const trayDepth = 5.0;
const trayCorner = 13.0;

/// What stands on each page. The first page is a picture instead.
final List<List<Prop>> worlds = [
  const [],
  growthWorld(),
  jarWorld(),
  vaultWorld(),
];
