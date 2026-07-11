(* demo.sml - apparent-temperature indices: wind chill, heat index, humidex,
   Steadman apparent temperature, dew point, and unit conversions.
   Deterministic: identical output on every run and both compilers. *)

structure W = Windchill

fun fmt x =
  let val x = if Real.== (x, 0.0) then 0.0 else x
  in Real.fmt (StringCvt.FIX (SOME 2)) x end

val () = print "Wind chill (NWS formula, Fahrenheit/mph):\n"
val () = print ("  0F,  15mph -> " ^ fmt (W.windChillF {tF=0.0, windMph=15.0}) ^ " F\n")
val () = print ("  32F, 10mph -> " ^ fmt (W.windChillF {tF=32.0, windMph=10.0}) ^ " F\n")
val () = print ("  60F, 20mph -> " ^ fmt (W.windChillF {tF=60.0, windMph=20.0})
                 ^ " F (out of range: T > 50F, returns input)\n")

val () = print "\nWind chill (Celsius/km-h):\n"
val () = print ("  -10C, 30km/h -> " ^ fmt (W.windChillC {tC = ~10.0, windKmh=30.0}) ^ " C\n")

val () = print "\nHeat index (Rothfusz polynomial):\n"
val () = print ("  90F, 70% rh -> " ^ fmt (W.heatIndexF {tF=90.0, rh=70.0}) ^ " F\n")
val () = print ("  32C, 60% rh -> " ^ fmt (W.heatIndexC {tC=32.0, rh=60.0}) ^ " C\n")

val () = print "\nHumidex (Canada):\n"
val () = print ("  30C air, 25C dew point -> " ^ fmt (W.humidexC {tC=30.0, dewC=25.0}) ^ "\n")

val () = print "\nSteadman apparent temperature:\n"
val () = print ("  25C, 60% rh, 5m/s wind -> "
                 ^ fmt (W.apparentTempC {tC=25.0, rh=0.6, windMs=5.0}) ^ " C\n")

val () = print "\nMagnus dew point:\n"
val () = print ("  20C, 50% rh -> " ^ fmt (W.dewPointC {tC=20.0, rh=0.5}) ^ " C\n")

val () = print "\nUnit conversions:\n"
val () = print ("  0C -> " ^ fmt (W.cToF 0.0) ^ " F,  100C -> " ^ fmt (W.cToF 100.0) ^ " F\n")
val () = print ("  32F -> " ^ fmt (W.fToC 32.0) ^ " C\n")
val () = print ("  100km/h -> " ^ fmt (W.kmhToMph 100.0)
                 ^ " mph,  60mph -> " ^ fmt (W.mphToKmh 60.0) ^ " km/h\n")
