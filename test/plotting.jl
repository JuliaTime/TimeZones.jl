@testset "ZonedDateTime plot recipe" begin
    # Note: in these tests we use `RecipesBase.apply_recipe` rather than `plot` as it
    # lets use avoid a Plots.jl dependency and issues with running that during tests.
    # `RecipesBase.apply_recipe` is not a documented API, but is fairly usable.
    # Comments above each use show the matching `plot` function command
    tz = FixedTimeZone("EST", -18000)
    start_zdt = ZonedDateTime(2017,1,1,0,0,0, tz)
    end_zdt = ZonedDateTime(2017,1,1,10,30,0, tz)
    zoned_dates = start_zdt:Hour(1):end_zdt

    # what the point should be after recipe is applied
    expected_dates = DateTime.(zoned_dates)

    @testset "No label (should now say the Timezone)" begin
        # The below use of `apply_recipe` is equivelent to:
        # plot(zoned_dates, 1:11)
        result, = RecipesBase.apply_recipe(Dict{Symbol, Any}(), zoned_dates, 1:11)
        xs, ys = result.args
        @test xs == expected_dates
        @test ys == 1:11
        @test result.plotattributes[:xguide] == "Time zone: EST"
    end

    @testset "label (should append to it)" begin
        # The below use of `apply_recipe` is equivelent to:
        # plot(zoned_dates, 1:11; xguide="X-Axis")
        result, = RecipesBase.apply_recipe(Dict{Symbol, Any}(:xguide=>"X-Axis"), zoned_dates, 1:11)
        xs, ys = result.args
        @test xs == expected_dates
        @test ys == 1:11
        @test result.plotattributes[:xguide] == "X-Axis (EST)"
    end

    @testset "No items" begin
        empty_xs = ZonedDateTime[]
        empty_ys = 0:-1
        result, = RecipesBase.apply_recipe(
           Dict{Symbol, Any}(:xguide=>"X-Axis"), empty_xs, empty_ys
        )
        xs, ys = result.args
        @test isempty(xs)  # not nesc same type
        @test ys == empty_ys

        @test result.plotattributes[:xguide] == "X-Axis"  # no change to axis
    end
end

@testset "ZonedDateTime on the y-axis" begin
    utc = tz"UTC"
    eastern = tz"America/New_York"
    instant = ZonedDateTime(2024, 7, 1, 12, utc)
    xs = [instant, astimezone(instant + Hour(1), eastern)]
    ys = [astimezone(instant, eastern), instant + Hour(1)]
    expected_xs = [DateTime(2024, 7, 1, 12), DateTime(2024, 7, 1, 13)]
    expected_ys = [DateTime(2024, 7, 1, 8), DateTime(2024, 7, 1, 9)]

    @testset "Numeric x and implicit x" begin
        result, = RecipesBase.apply_recipe(Dict{Symbol, Any}(), 1:2, ys)
        @test result.args == (1:2, expected_ys)
        @test result.plotattributes[:yguide] == "Time zone: America/New_York"
        @test !haskey(result.plotattributes, :xguide)

        result, = RecipesBase.apply_recipe(Dict{Symbol, Any}(), ys)
        @test result.args == (expected_ys,)
        @test result.plotattributes[:yguide] == "Time zone: America/New_York"
    end

    @testset "Both axes use their own time zone" begin
        attrs = Dict{Symbol, Any}(:xguide => "Departure", :yguide => "Arrival")
        result, = RecipesBase.apply_recipe(attrs, xs, ys)
        @test result.args == (expected_xs, expected_ys)
        @test result.plotattributes[:xguide] == "Departure (UTC)"
        @test result.plotattributes[:yguide] == "Arrival (America/New_York)"
    end

    @testset "Empty y" begin
        attrs = Dict{Symbol, Any}(:yguide => "Arrival")
        result, = RecipesBase.apply_recipe(attrs, 1:0, ZonedDateTime[])
        @test result.args[1] == 1:0
        @test isempty(result.args[2])
        @test result.plotattributes[:yguide] == "Arrival"
    end
end
