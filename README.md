# sml-windchill

Zero-dependency Standard ML library for **apparent temperature indices**: NWS wind chill, NOAA heat index (Rothfusz polynomial), Canadian humidex, Steadman apparent temperature, Magnus dew point, and unit-conversion helpers.

## API

```sml
signature WINDCHILL =
sig
  val windChillF    : {tF:real, windMph:real} -> real      (* NWS formula *)
  val windChillC    : {tC:real, windKmh:real} -> real
  val heatIndexF    : {tF:real, rh:real} -> real           (* rh 0..100 % *)
  val heatIndexC    : {tC:real, rh:real} -> real
  val humidexC      : {tC:real, dewC:real} -> real
  val apparentTempC : {tC:real, rh:real, windMs:real} -> real  (* rh 0..1 *)
  val dewPointC     : {tC:real, rh:real} -> real               (* rh 0..1 *)
  val cToF : real -> real    val fToC : real -> real
  val kmhToMph : real -> real    val mphToKmh : real -> real
end
```

## Example

```sml
val wc = Windchill.windChillF {tF=0.0, windMph=15.0}   (* ~-19 F *)
val hi = Windchill.heatIndexF {tF=90.0, rh=70.0}       (* ~105 F *)
val hx = Windchill.humidexC   {tC=30.0, dewC=25.0}     (* ~42 *)
val dp = Windchill.dewPointC  {tC=20.0, rh=0.5}        (* ~9.3 C *)
```

## Scope and limitations

- **Wind chill**: NWS 2001 formula; returns input temperature when T > 50 °F or wind < 3 mph.
- **Heat index**: Rothfusz polynomial; `rh` is a **percentage (0..100)**; returns input temperature below 80 °F.
- **Humidex**: Canadian formula using Buck vapour-pressure approximation.
- **apparentTempC** / **dewPointC**: `rh` is a **fraction (0..1)**.
- No solar radiation or clothing corrections.

## Build and test

```
make all-tests   # MLton + Poly/ML
make test        # MLton only
make test-poly   # Poly/ML only
```
