structure Windchill :> WINDCHILL =
struct
  fun cToF c     = c * 9.0 / 5.0 + 32.0
  fun fToC f     = (f - 32.0) * 5.0 / 9.0
  (* the international mile is exactly 1.609344 km *)
  fun kmhToMph k = k / 1.609344
  fun mphToKmh m = m * 1.609344

  fun windChillF {tF, windMph} =
    if tF > 50.0 orelse windMph < 3.0 then tF
    else
      let val v016 = Math.pow (windMph, 0.16)
      in 35.74 + 0.6215 * tF - 35.75 * v016 + 0.4275 * tF * v016 end

  fun windChillC {tC, windKmh} =
    fToC (windChillF {tF = cToF tC, windMph = kmhToMph windKmh})

  (* NWS heat index; rh is a percentage 0..100. The simple Steadman form,
     averaged with the temperature, decides whether the Rothfusz regression
     applies, and is the result when it does not; the regression is adjusted
     at very low and very high humidity. Below 40 F, where the simple form
     drifts far under the temperature, T is returned (as NCL does). *)
  fun heatIndexF {tF, rh} =
    let
      val t = tF
      val r = rh
      val simple = 0.5 * (t + 61.0 + (t - 68.0) * 1.2 + r * 0.094)
      val avg = (simple + t) / 2.0
      val adjust =
        if r < 13.0 andalso t >= 80.0 andalso t <= 112.0 then
          ~((13.0 - r) / 4.0 * Math.sqrt ((17.0 - Real.abs (t - 95.0)) / 17.0))
        else if r > 85.0 andalso t >= 80.0 andalso t <= 87.0 then
          (r - 85.0) / 10.0 * ((87.0 - t) / 5.0)
        else 0.0
    in
      if t < 40.0 then t
      else if avg < 80.0 then avg
      else
        ~42.379
        + 2.04901523   * t
        + 10.14333127  * r
        - 0.22475541   * t * r
        - 0.00683783   * t * t
        - 0.05481717   * r * r
        + 0.00122874   * t * t * r
        + 0.00085282   * t * r * r
        - 0.00000199   * t * t * r * r
        + adjust
    end

  fun heatIndexC {tC, rh} =
    fToC (heatIndexF {tF = cToF tC, rh = rh})

  (* Canadian Humidex *)
  fun humidexC {tC, dewC} =
    let
      val dewK = dewC + 273.15
      val e    = 6.11 * Math.exp (5417.753 * (1.0 / 273.16 - 1.0 / dewK))
    in tC + 0.5555 * (e - 10.0) end

  (* Steadman apparent temperature; rh is 0..1 *)
  fun apparentTempC {tC, rh, windMs} =
    let val e = rh * 6.105 * Math.exp (17.27 * tC / (237.7 + tC))
    in tC + 0.33 * e - 0.70 * windMs - 4.0 end

  (* Magnus dew point; rh is 0..1 *)
  fun dewPointC {tC, rh} =
    let
      val a     = 17.62
      val b     = 243.12
      val alpha = Math.ln rh + a * tC / (b + tC)
    in b * alpha / (a - alpha) end
end
