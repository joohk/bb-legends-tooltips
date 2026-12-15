// Fixes for Nested Tooltips' UI code (ui/mods/msu/nested_tooltips.js), loaded after it.
//
// Layered armor and helmets. Nested Tooltips shows every tooltip in the game, and before drawing one it walks every
// list inside the tooltip's lines, treating each item as a tooltip line ("icon" in item). Legends' layered armor and
// helmets put their layer pictures in such a list (imageOverlayPath: file names, drawn over the item's picture). A
// file name isn't a line, so the walk throws a TypeError ("Cannot use 'in' operator to search for 'icon' in
// legend_armor/....png") and the tooltip isn't shown. The wrapper below hands the walk only the items that are lines
// (objects), so lists of file names or other plain values are left as they are, for Legends to draw.
(function ()
{
	var NT = (typeof MSU !== "undefined" && MSU !== null) ? MSU.NestedTooltip : undefined;
	if (NT === undefined || NT === null || typeof NT.replaceIconImagesWithPlaceholders !== "function")
	{
		console.error("[NTL] Nested Tooltips' replaceIconImagesWithPlaceholders wasn't found: layered armor and helmets may show no tooltip");
		return;
	}
	if (NT.replaceIconImagesWithPlaceholders.NTLegendsLines === true)
		return;   // already wrapped

	var original = NT.replaceIconImagesWithPlaceholders;
	var wrapped = function (_backendData)
	{
		if (!Array.isArray(_backendData))
			return original.call(this, _backendData);
		var lines = [];
		for (var i = 0; i < _backendData.length; ++i)
		{
			var item = _backendData[i];
			if (item !== null && typeof item === "object")
				lines.push(item);
		}
		// The walk changes the lines themselves, so handing it a shorter list of the same lines changes them all
		return original.call(this, lines.length === _backendData.length ? _backendData : lines);
	};
	wrapped.NTLegendsLines = true;
	// The walk calls itself through this property for nested lists, so those go through the wrapper too
	NT.replaceIconImagesWithPlaceholders = wrapped;
})();
