# ==============================================================================
# 脚本功能：仅展示福建省厦门市底图并叠加 POI 数据
# ==============================================================================

# 1. 加载必要的库
library(sf)
library(ggplot2)
library(ggspatial)
library(cowplot)

# 2. 设置文件路径
input_file  <- "/Users/yangshuang/Desktop/火电发电量反演/第一次会议-20260329/作业/poi_data_wgs84.csv"
output_path <- "/Users/yangshuang/Desktop/火电发电量反演/第一次会议-20260329/作业/xiamen_poi_distribution.png"

# 3. 读取并处理数据
# 读取 CSV
poi_df <- read.csv(input_file)
# 转换为 sf 对象
poi_sf <- st_as_sf(poi_df, coords = c("wgs_lng", "wgs_lat"), crs = 4326)

# 获取厦门市行政边界 (350200 是厦门的 adcode)
# 这里获取的是厦门各区划的详细地图
xiamen_map <- sf::st_read("https://geo.datav.aliyun.com/areas_v3/bound/350200_full.json")

# 4. 创建厦门地图主图
p_xiamen <- ggplot() +
  # 背景：厦门各区面状图层
  geom_sf(data = xiamen_map,
          fill = "gray98",      
          color = "gray60", 
          linewidth = 0.5) +
  
  # 核心：POI 点图层
  # 自动过滤掉不在厦门范围内的点
  geom_sf(data = poi_sf,
          color = "#E41A1C",    
          size = 0.6,           # 范围缩小了，点可以稍微大一点
          alpha = 0.8) +        
  
  # 添加各个区的名称标注 (可选)
  geom_sf_text(data = xiamen_map, aes(label = name), size = 3, color = "gray30") +
  
  # 地图修饰（比例尺、指北针）
  ggspatial::annotation_scale(location = "bl", width_hint = 0.2) +
  ggspatial::annotation_north_arrow(location = "tl", 
                                    which_north = "true",
                                    pad_y = unit(0.5, "cm"),
                                    style = north_arrow_fancy_orienteering) +
  
  # 主题美化
  theme_bw(base_size = 14) +
  theme(
    panel.grid = element_line(color = "gray90", linetype = "dashed", linewidth = 0.2),
    panel.background = element_rect(fill = "aliceblue"), # 将海洋部分设为浅蓝色
    plot.title = element_text(hjust = 0.5, face = "bold")
  ) +
  
  # 设定显示范围 (经纬度手动微调以适配厦门全境)
  coord_sf(xlim = c(117.85, 118.5), 
           ylim = c(24.4, 24.95), 
           expand = FALSE) +
  
  labs(title = "厦门市充电站分布图",
       x = "经度", y = "纬度")

# 5. 保存结果
message("正在保存厦门地图至: ", output_path)
ggsave(filename = output_path, 
       plot = p_xiamen, 
       width = 8, 
       height = 7, 
       dpi = 400)

print("厦门制图完成！")