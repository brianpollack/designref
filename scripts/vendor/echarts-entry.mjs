// Entry for the ECharts bundle (scripts/vendor-echarts.sh). ECharts is modular: importing only the bar
// chart, the pieces a bar chart needs and the SVG renderer leaves out every other chart type, which is
// most of the 1 MB full build. Exposes window.echarts, the same global the full build uses.
import * as echarts from 'echarts/core';
import { BarChart } from 'echarts/charts';
import { GridComponent, TooltipComponent, AriaComponent, TitleComponent } from 'echarts/components';
import { SVGRenderer } from 'echarts/renderers';

echarts.use([BarChart, GridComponent, TooltipComponent, AriaComponent, TitleComponent, SVGRenderer]);
window.echarts = echarts;
