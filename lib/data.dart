import 'package:flutter/material.dart';


class Actions {
  static const String open = "open";
  static const String close = "close";
  static const String lock = "lock";
  static const String unlock = "unlock";
  static const String unlockShortly = "unlock_shortly";
  static List<String> all = <String>[open, close, lock, unlock, unlockShortly];
  // not const because we will assign it to some groups and later can be change
  // in the screen of actions
}

class User {
  String name;
  String credential;
  String avatarAssetPath;   // ruta al archivo dentro de assets/faces/

  User(this.name, this.credential)
      : avatarAssetPath = "assets/faces/${name.toLowerCase()}.png";

  @override
  String toString() => 'User(name:$name, credential:$credential)';
}


class Schedule {
  late List<int> weekdays; // DateTime.monday==1, DateTime.sunday==7
  late DateTime fromDate;
  late DateTime toDate;
  late TimeOfDay fromTime;
  late TimeOfDay toTime;

  Schedule(this.weekdays, this.fromDate, this.toDate, this.fromTime, this.toTime);
}

class UserGroup {
  late String name;
  late String description;
  late List<String> areas; // where
  late Schedule schedule; // when
  late List<String> actions; // what
  late List<User> users; // who

  UserGroup(this.name, this.description, this.areas, this.schedule, this.actions, this.users);
}

// This class replaces what we would get from a new http request to the server,
// asking for all the user groups, something like http://localhost:8080/get_user_groups
// that would return them as a string answer in JSON format
class Data {
  // Admin
  static Schedule scheduleAdmin = Schedule(
      [DateTime.monday, DateTime.tuesday, DateTime.wednesday, DateTime.thursday,
        DateTime.friday, DateTime.saturday, DateTime.sunday],
      DateTime(2023, 1, 1), DateTime(2026, 1, 1),
      TimeOfDay(hour: 0, minute: 0), TimeOfDay(hour: 23, minute: 59)
  );
  static UserGroup admin = UserGroup("admin", "administrators", ["building",],
      scheduleAdmin, Actions.all, [User("Ana", "89325"), User("Aureli", "87325"),]
  );

  // Managers
  static Schedule scheduleManagers = Schedule(
      [DateTime.monday, DateTime.tuesday, DateTime.wednesday, DateTime.thursday,
        DateTime.friday, DateTime.saturday,],
      DateTime(2023, 9, 1), DateTime(2024, 8, 30),
      TimeOfDay(hour: 7, minute: 0), TimeOfDay(hour: 22, minute: 0)
  );
  static UserGroup managers = UserGroup("managers",
      "the CEO, CTO and heads of department", ["building",],
      scheduleManagers, Actions.all, [User("Manel", "43762"), User("Miquel", "77832"),
        User("Maria", "89324"), User("Maure", "12345"),]
  );

  // Employees
  static Schedule scheduleEmployees = Schedule(
      [DateTime.monday, DateTime.tuesday, DateTime.wednesday, DateTime.thursday,
        DateTime.friday,],
      DateTime(2023, 9, 1), DateTime(2024, 3, 1),
      TimeOfDay(hour: 7, minute: 0), TimeOfDay(hour: 20, minute: 0)
  );
  static UserGroup employees = UserGroup("employees",
      "employees of own departments plus oursourcing companies",
      ["ground_floor", "room3", "corridor"],
      scheduleEmployees, [Actions.open, Actions.close, Actions.unlockShortly], [User("Eva", "89325"), User("Eulalia", "87325"),
        User("Esteve", "43623"),]
  );

  static List<UserGroup> userGroups = [admin, managers, employees];

  // defaults for new user group
  static Schedule defaultSchedule = Schedule(
      [DateTime.monday, DateTime.tuesday, DateTime.wednesday, DateTime.thursday,
        DateTime.friday,],
      DateTime.now(), DateTime.now().add(const Duration(days: 365)),
      TimeOfDay(hour: 8, minute: 0), TimeOfDay(hour: 19, minute: 0)
  );
  static List<String> defaultAreas = ["ground_floor", "room3", "corridor"];
  static List<String> defaultActions = ["open", "close"];
  static String defaultName = "new group";
  static String defaultDescription = "";

  // for target desktop windows and linux
  static Map<String, String> images = {
    'ana' : 'faces/ana.png',
    'aureli' : 'faces/aureli.png',
    'manel' : 'faces/manel.png',
    'miquel' : 'faces/miquel.png',
    'maria' : 'faces/maria.png',
    'maure' : 'faces/maure.png',
    'eva' : 'faces/eva.png',
    'eulalia' : 'faces/eulalia.png',
    'esteve' : 'faces/esteve.png',
    'new user': 'faces/new_user.png',
  };
  /*
  // for target Web, Android
  // image hosting service https://imgbb.com/
  static Map<String, String> images = {
    'ana' : 'https://i.ibb.co/M6Z5Xvm/ana.png',
    'aureli' : 'https://i.ibb.co/Yj6g20G/aureli.png',
    'manel' : 'https://i.ibb.co/K64f1N7/manel.png',
    'miquel' : 'https://i.ibb.co/cCmpb7G/miquel.png',
    'maria' : 'https://i.ibb.co/6Z4xMSk/maria.png',
    'maure' : 'https://i.ibb.co/Cb5b5BC/maure.png',
    'eva' : 'https://i.ibb.co/2jydPBB/eva.png',
    'eulalia' : 'https://i.ibb.co/fS6trmp/eulalia.png',
    'esteve' : 'https://i.ibb.co/f2DpsMN/esteve.png',
    'new user': 'https://i.ibb.co/Bs5vYLP/new-user.png',
  };
   */
}
