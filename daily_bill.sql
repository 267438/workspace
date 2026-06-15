/*
 Navicat Premium Data Transfer

 Source Server         : localhost
 Source Server Type    : MySQL
 Source Server Version : 80406
 Source Host           : localhost:3306
 Source Schema         : jizhang

 Target Server Type    : MySQL
 Target Server Version : 80406
 File Encoding         : 65001

 Date: 17/05/2026 13:44:44
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for daily_bill
-- ----------------------------
DROP TABLE IF EXISTS `daily_bill`;
CREATE TABLE `daily_bill`  (
  `id` bigint(0) NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` bigint(0) NULL DEFAULT NULL COMMENT '用户ID',
  `bill_date` date NOT NULL COMMENT '账单日期，必填，格式：2026-03-24',
  `type` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'expense' COMMENT '类型：income-收入，expense-支出',
  `amount` decimal(12, 2) NOT NULL COMMENT '金额，正数=收入，负数=支出（防类型歧义）',
  `category` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '消费类别，如：餐饮/交通/工资（预置字典值）',
  `category_id` bigint(0) NULL DEFAULT NULL COMMENT '分类ID（关联bill_category表）',
  `description` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '明细描述，如：星巴克咖啡',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '备注',
  `upload_task_id` char(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '关联上传任务ID（MD5(file+time)生成），手动添加时为NULL',
  `excel_row_num` int(0) NULL DEFAULT NULL COMMENT '原始Excel行号（用于错误定位），手动添加时为NULL',
  `create_time` datetime(0) NOT NULL DEFAULT CURRENT_TIMESTAMP(0) COMMENT '数据入库时间',
  `update_time` datetime(0) NOT NULL DEFAULT CURRENT_TIMESTAMP(0) ON UPDATE CURRENT_TIMESTAMP(0),
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_bill_task_row`(`bill_date`, `upload_task_id`, `excel_row_num`) USING BTREE,
  INDEX `idx_category_date`(`category`, `bill_date`) USING BTREE,
  INDEX `idx_upload_task`(`upload_task_id`) USING BTREE,
  INDEX `idx_user_id`(`user_id`) USING BTREE,
  INDEX `idx_category_id`(`category_id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci COMMENT = '日常账单明细表（由Excel导入生成）' ROW_FORMAT = Dynamic;

SET FOREIGN_KEY_CHECKS = 1;
