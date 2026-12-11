@testset "FixedTimeZone" begin
    @test isbitstype(FixedTimeZone)

    @test FixedTimeZone("0123") === FixedTimeZone("UTC+01:23", 4980)
    @test FixedTimeZone("+0123") === FixedTimeZone("UTC+01:23", 4980)
    @test FixedTimeZone("-0123") === FixedTimeZone("UTC-01:23", -4980)
    @test FixedTimeZone("01:23") === FixedTimeZone("UTC+01:23", 4980)
    @test FixedTimeZone("+01:23") === FixedTimeZone("UTC+01:23", 4980)
    @test FixedTimeZone("-01:23") === FixedTimeZone("UTC-01:23", -4980)
    @test FixedTimeZone("01:23:45") === FixedTimeZone("UTC+01:23:45", 5025)
    @test FixedTimeZone("+01:23:45") === FixedTimeZone("UTC+01:23:45", 5025)
    @test FixedTimeZone("-01:23:45") === FixedTimeZone("UTC-01:23:45", -5025)
    @test FixedTimeZone("99:99:99") === FixedTimeZone("UTC+99:99:99", 362439)
    @test FixedTimeZone("UTC") === FixedTimeZone("UTC", 0)
    @test FixedTimeZone("UTC+00") === FixedTimeZone("UTC", 0)
    @test FixedTimeZone("UTC+1") === FixedTimeZone("UTC+01:00", 3600)
    @test FixedTimeZone("UTC-1") === FixedTimeZone("UTC-01:00", -3600)
    @test FixedTimeZone("UTC+01") === FixedTimeZone("UTC+01:00", 3600)
    @test FixedTimeZone("UTC-01") === FixedTimeZone("UTC-01:00", -3600)
    @test FixedTimeZone("UTC+0123") === FixedTimeZone("UTC+01:23", 4980)
    @test FixedTimeZone("UTC-0123") === FixedTimeZone("UTC-01:23", -4980)

    @test FixedTimeZone("+01") === FixedTimeZone("UTC+01:00", 3600)
    @test FixedTimeZone("-02") === FixedTimeZone("UTC-02:00", -7200)
    @test FixedTimeZone("+00:30") === FixedTimeZone("UTC+00:30", 1800)
    @test FixedTimeZone("-00:30") === FixedTimeZone("UTC-00:30", -1800)

    @test_throws ArgumentError FixedTimeZone("1")
    @test_throws ArgumentError FixedTimeZone("01")
    @test_throws ArgumentError FixedTimeZone("123")
    @test_throws ArgumentError FixedTimeZone("012345")
    @test_throws ArgumentError FixedTimeZone("0123:45")
    @test_throws ArgumentError FixedTimeZone("01:2345")
    @test_throws ArgumentError FixedTimeZone("01:-23:45")
    @test_throws ArgumentError FixedTimeZone("01:23:-45")
    @test_throws ArgumentError FixedTimeZone("01:23:45:67")
    @test_throws ArgumentError FixedTimeZone("UTC1")
    @test_throws ArgumentError FixedTimeZone("+1")
    @test_throws ArgumentError FixedTimeZone("-2")

    @testset "equality" begin
        est = FixedTimeZone("EST", -18000)
        utc_minus_five = FixedTimeZone("UTC-5")
        @test est == utc_minus_five
        @test !isequal(est, utc_minus_five)
        @test isequal(est, FixedTimeZone(est.name, est.offset))
        @test hash(est) == hash(utc_minus_five)
        @test hash(est) != hash(est.offset)

        zones = Dict(est => :abbreviation, utc_minus_five => :offset)
        @test zones[FixedTimeZone("EST", -18000)] == :abbreviation
        @test zones[utc_minus_five] == :offset

        # Two representations of midsummer time can split the same total offset differently.
        summer = FixedTimeZone("SUM", 7200, 3600)
        double_summer = FixedTimeZone("SUM", 3600, 7200)
        @test summer == double_summer
        @test !isequal(summer, double_summer)
        @test hash(summer) == hash(double_summer)
        zones = Dict(summer => :summer, double_summer => :double_summer)
        @test zones[FixedTimeZone("SUM", 7200, 3600)] == :summer
        @test zones[FixedTimeZone("SUM", 3600, 7200)] == :double_summer
        @test !isequal(summer, FixedTimeZone("SUM", 10800))

        @test FixedTimeZone("Z") == FixedTimeZone("UTC")
        @test est != FixedTimeZone("EST", -14400)
        @test FixedTimeZone("EDT", -18000, 3600) != FixedTimeZone("UTC-4")
    end

    @testset "broadcastable" begin
        # Validate that FixedTimeZone is treated as a scalar during broadcasting
        fixed_tz = FixedTimeZone("UTC")
        @test size(fixed_tz .== fixed_tz) == ()
    end
end
