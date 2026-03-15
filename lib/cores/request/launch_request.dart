import 'package:mepov/cores/config/request/base_request.dart';
import 'package:mepov/cores/models/launch.dart';

class LaunchRequest extends BaseRequest<Launch> {
  LaunchRequest() : super(table: 'launch', fromMap: Launch.fromMap);
}
