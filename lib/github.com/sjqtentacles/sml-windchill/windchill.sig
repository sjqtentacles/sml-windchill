signature WINDCHILL =
sig
  (* NWS wind chill formula (Fahrenheit, mph)
     Valid: T <= 50 F, V >= 3 mph. Returns T if out of range. *)
  val windChillF : {tF:real, windMph:real} -> real

  (* Wind chill in Celsius (km/h). Converts to F/mph, applies WC formula, converts back. *)
  val windChillC : {tC:real, windKmh:real} -> real

  (* NOAA/NWS heat index (Fahrenheit); rh is a percentage (0..100).
     The simple form 0.5*(T + 61 + 1.2*(T-68) + 0.094*rh) is averaged with T.
     If that is at least 80 F, the result is the Rothfusz polynomial with the
     NWS adjustments for rh < 13 (80..112 F) and rh > 85 (80..87 F).
     Otherwise it is that average, which can be slightly below T. Below 40 F the
     heat index has no meaning and T is returned. *)
  val heatIndexF : {tF:real, rh:real} -> real

  (* Heat index in Celsius; rh is a percentage (0..100). *)
  val heatIndexC : {tC:real, rh:real} -> real

  (* Humidex (Canada): tC=air temp, dewC=dew point, both in Celsius *)
  val humidexC : {tC:real, dewC:real} -> real

  (* Steadman apparent temperature (Celsius):
     tC=dry bulb, rh=0..1, windMs=wind speed m/s *)
  val apparentTempC : {tC:real, rh:real, windMs:real} -> real

  (* Dew point in Celsius from temperature and relative humidity (0..1) *)
  val dewPointC : {tC:real, rh:real} -> real

  (* Unit helpers *)
  val cToF     : real -> real
  val fToC     : real -> real
  val kmhToMph : real -> real
  val mphToKmh : real -> real
end
