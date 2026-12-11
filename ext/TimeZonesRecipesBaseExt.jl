module TimeZonesRecipesBaseExt

using TimeZones
using RecipesBase: RecipesBase, @recipe

# Display each axis in the local time of its first value, and include that time
# zone in the axis label (see the discussion in PR #251).
function zoned_axis!(plotattributes, guide, values)
    isempty(values) && return []

    tz = timezone(first(values))
    label = get(plotattributes, guide, "")
    plotattributes[guide] = isempty(label) ? "Time zone: $tz" : "$label ($tz)"
    return DateTime.(astimezone.(values, tz))
end

@recipe function f(xs::AbstractVector{<:ZonedDateTime}, ys)
    zoned_axis!(plotattributes, :xguide, xs), ys
end

@recipe function f(xs, ys::AbstractVector{<:ZonedDateTime})
    xs, zoned_axis!(plotattributes, :yguide, ys)
end

@recipe function f(xs::AbstractVector{<:ZonedDateTime}, ys::AbstractVector{<:ZonedDateTime})
    zoned_axis!(plotattributes, :xguide, xs), zoned_axis!(plotattributes, :yguide, ys)
end

@recipe function f(ys::AbstractVector{<:ZonedDateTime})
    zoned_axis!(plotattributes, :yguide, ys)
end

end # module
