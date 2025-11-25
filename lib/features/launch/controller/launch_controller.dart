import 'package:mepov/cores/helpers/hash.dart';
import 'package:mepov/cores/models/launch.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/request/launch_request.dart';
import 'package:mepov/cores/request/user_request.dart';

class LaunchController {
  Future<void> init() async {
    final launch = await LaunchRequest.getLast();

    if (launch == null) {
      final user = User.fromMap({
        'name': 'John Doe',
        'username': 'admin',
        'password': Hash.make('admin@1234'),
        'state': true,
        'role': 'admin',
      });

      await UserRequest.store(user);
      await LaunchRequest.store(Launch.fromMap({'state': true}));
    }
  }
}
