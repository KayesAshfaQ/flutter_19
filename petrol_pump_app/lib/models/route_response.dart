// To parse this JSON data, do
//
//     final routeResponse = routeResponseFromMap(jsonString);

import 'dart:convert';

RouteResponse routeResponseFromMap(String str) => RouteResponse.fromMap(json.decode(str));

String routeResponseToMap(RouteResponse data) => json.encode(data.toMap());

class RouteResponse {
    final String? code;
    final List<Route>? routes;
    final List<Waypoint>? waypoints;

    RouteResponse({
        this.code,
        this.routes,
        this.waypoints,
    });

    factory RouteResponse.fromMap(Map<String, dynamic> json) => RouteResponse(
        code: json["code"],
        routes: json["routes"] == null ? [] : List<Route>.from(json["routes"]!.map((x) => Route.fromMap(x))),
        waypoints: json["waypoints"] == null ? [] : List<Waypoint>.from(json["waypoints"]!.map((x) => Waypoint.fromMap(x))),
    );

    Map<String, dynamic> toMap() => {
        "code": code,
        "routes": routes == null ? [] : List<dynamic>.from(routes!.map((x) => x.toMap())),
        "waypoints": waypoints == null ? [] : List<dynamic>.from(waypoints!.map((x) => x.toMap())),
    };
}

class Route {
    final List<Leg>? legs;
    final String? weightName;
    final Geometry? geometry;
    final double? weight;
    final double? duration;
    final double? distance;

    Route({
        this.legs,
        this.weightName,
        this.geometry,
        this.weight,
        this.duration,
        this.distance,
    });

    factory Route.fromMap(Map<String, dynamic> json) => Route(
        legs: json["legs"] == null ? [] : List<Leg>.from(json["legs"]!.map((x) => Leg.fromMap(x))),
        weightName: json["weight_name"],
        geometry: json["geometry"] == null ? null : Geometry.fromMap(json["geometry"]),
        weight: json["weight"]?.toDouble(),
        duration: json["duration"]?.toDouble(),
        distance: json["distance"]?.toDouble(),
    );

    Map<String, dynamic> toMap() => {
        "legs": legs == null ? [] : List<dynamic>.from(legs!.map((x) => x.toMap())),
        "weight_name": weightName,
        "geometry": geometry?.toMap(),
        "weight": weight,
        "duration": duration,
        "distance": distance,
    };
}

class Geometry {
    final List<List<double>>? coordinates;
    final String? type;

    Geometry({
        this.coordinates,
        this.type,
    });

    factory Geometry.fromMap(Map<String, dynamic> json) => Geometry(
        coordinates: json["coordinates"] == null ? [] : List<List<double>>.from(json["coordinates"]!.map((x) => List<double>.from(x.map((x) => x?.toDouble())))),
        type: json["type"],
    );

    Map<String, dynamic> toMap() => {
        "coordinates": coordinates == null ? [] : List<dynamic>.from(coordinates!.map((x) => List<dynamic>.from(x.map((x) => x)))),
        "type": type,
    };
}

class Leg {
    final List<dynamic>? steps;
    final double? weight;
    final String? summary;
    final double? duration;
    final double? distance;

    Leg({
        this.steps,
        this.weight,
        this.summary,
        this.duration,
        this.distance,
    });

    factory Leg.fromMap(Map<String, dynamic> json) => Leg(
        steps: json["steps"] == null ? [] : List<dynamic>.from(json["steps"]!.map((x) => x)),
        weight: json["weight"]?.toDouble(),
        summary: json["summary"],
        duration: json["duration"]?.toDouble(),
        distance: json["distance"]?.toDouble(),
    );

    Map<String, dynamic> toMap() => {
        "steps": steps == null ? [] : List<dynamic>.from(steps!.map((x) => x)),
        "weight": weight,
        "summary": summary,
        "duration": duration,
        "distance": distance,
    };
}

class Waypoint {
    final String? hint;
    final List<double>? location;
    final String? name;
    final double? distance;

    Waypoint({
        this.hint,
        this.location,
        this.name,
        this.distance,
    });

    factory Waypoint.fromMap(Map<String, dynamic> json) => Waypoint(
        hint: json["hint"],
        location: json["location"] == null ? [] : List<double>.from(json["location"]!.map((x) => x?.toDouble())),
        name: json["name"],
        distance: json["distance"]?.toDouble(),
    );

    Map<String, dynamic> toMap() => {
        "hint": hint,
        "location": location == null ? [] : List<dynamic>.from(location!.map((x) => x)),
        "name": name,
        "distance": distance,
    };
}
