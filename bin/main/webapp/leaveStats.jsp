<%@ page contentType="text/html; charset=utf-8" %>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html>
<head>
    <title>연차 사용 통계</title>
    <style>
        /* Toss Style CSS (위와 동일한 테마) */
        body { margin: 0; padding: 0; background-color: #f2f4f6; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif; color: #191f28; }
        .container { max-width: 800px; margin: 40px auto; padding: 0 20px; }
        .card { background: white; border-radius: 24px; padding: 30px; box-shadow: 0 2px 10px rgba(0,0,0,0.03); margin-bottom: 20px; }
        h2 { font-size: 24px; font-weight: 700; margin-bottom: 20px; }
        
        /* Filter Styles */
        .filter-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 15px; }
        .radio-group { display: flex; gap: 8px; flex-wrap: wrap; margin-bottom: 15px; }
        .radio-label {
            cursor: pointer; padding: 8px 16px; border-radius: 20px; border: 1px solid #d1d6db;
            color: #4e5968; font-weight: 500; font-size: 14px; transition: 0.2s; background: white;
        }
        input[type="radio"] { display: none; }
        input[type="radio"]:checked + .radio-label { background-color: #3182f6; color: white; border-color: #3182f6; }
        
        select {
            padding: 10px 16px; border-radius: 12px; border: 1px solid #d1d6db; 
            font-size: 15px; background-color: white; cursor: pointer; outline: none; font-weight: 600;
        }

        /* Stats List Style */
        .stat-item { display: flex; justify-content: space-between; align-items: center; padding: 16px 0; border-bottom: 1px solid #f2f4f6; }
        .stat-info { display: flex; align-items: center; gap: 15px; }
        .avatar { width: 40px; height: 40px; background-color: #f2f4f6; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-weight: bold; color: #8b95a1; }
        .text-group { display: flex; flex-direction: column; }
        .name { font-weight: 600; font-size: 16px; }
        .dept { font-size: 13px; color: #8b95a1; }
        
        .stat-numbers { text-align: right; }
        .remain { font-size: 18px; font-weight: 700; color: #3182f6; }
        .sub-text { font-size: 13px; color: #8b95a1; }
        
        button.action-btn { background: #3182f6; color: white; border: none; padding: 10px 20px; border-radius: 8px; font-weight: bold; cursor: pointer; width: 100%; margin-top: 10px;}
    </style>
</head>
<body>
    <div class="container">
        <form action="leaveStats.jsp" method="get">
            <div class="card">
                <h2>🏖️ 연차 사용 현황</h2>
                
                <div class="radio-group">
                    <label>
                        <input type="radio" name="dept" value="ALL" <%= "ALL".equals(request.getParameter("dept")) || request.getParameter("dept") == null ? "checked" : "" %>>
                        <span class="radio-label">전체</span>
                    </label>
                    <label>
                        <input type="radio" name="dept" value="MANAGEMENT" <%= "MANAGEMENT".equals(request.getParameter("dept")) ? "checked" : "" %>>
                        <span class="radio-label">경영관리</span>
                    </label>
                    <label>
                        <input type="radio" name="dept" value="MARKETING" <%= "MARKETING".equals(request.getParameter("dept")) ? "checked" : "" %>>
                        <span class="radio-label">마케팅</span>
                    </label>
                    <label>
                        <input type="radio" name="dept" value="RESEARCH" <%= "RESEARCH".equals(request.getParameter("dept")) ? "checked" : "" %>>
                        <span class="radio-label">연구소</span>
                    </label>
                    <label>
                        <input type="radio" name="dept" value="DEVELOPMENT" <%= "DEVELOPMENT".equals(request.getParameter("dept")) ? "checked" : "" %>>
                        <span class="radio-label">개발팀</span>
                    </label>
                </div>

                <div class="filter-header">
                    <span style="font-weight:600; color:#4e5968;">정렬 기준</span>
                    <select name="sort" onchange="this.form.submit()">
                        <option value="REMAIN_DESC" <%= "REMAIN_DESC".equals(request.getParameter("sort")) ? "selected" : "" %>>남은 연차 많은 순</option>
                        <option value="REMAIN_ASC" <%= "REMAIN_ASC".equals(request.getParameter("sort")) ? "selected" : "" %>>남은 연차 적은 순</option>
                        <option value="USED_DESC" <%= "USED_DESC".equals(request.getParameter("sort")) ? "selected" : "" %>>많이 사용한 순</option>
                        <option value="TOTAL_DESC" <%= "TOTAL_DESC".equals(request.getParameter("sort")) ? "selected" : "" %>>총 연차 많은 순</option>
                    </select>
                </div>
                <button type="submit" class="action-btn">조회 적용</button>
            </div>
        </form>

        <div class="card">
            <%
                String dept = request.getParameter("dept");
                String sort = request.getParameter("sort");
                if(sort == null) sort = "REMAIN_DESC";

                Connection conn = null;
                PreparedStatement pstmt = null;
                ResultSet rs = null;

                try {
                    Class.forName("oracle.jdbc.driver.OracleDriver");
                    conn = DriverManager.getConnection("jdbc:oracle:thin:@localhost:1521:xe", "team_project", "teamproject");

                    String sql = "SELECT E.NAME, E.DEPARTMENT, L.TOTAL_DAYS, L.USED_DAYS, (L.TOTAL_DAYS - L.USED_DAYS) AS REMAIN " +
                                 "FROM EMPLOYEE E " +
                                 "JOIN EMPLOYEE_LEAVE L ON E.EMPLOYEE_ID = L.EMPLOYEE_ID ";
                    
                    if(dept != null && !dept.equals("ALL")) {
                        sql += "WHERE E.DEPARTMENT = ? ";
                    }

                    // 정렬 로직 (SQL Injection 방지를 위해 IF문 처리)
                    if(sort.equals("REMAIN_ASC")) sql += "ORDER BY REMAIN ASC";
                    else if(sort.equals("USED_DESC")) sql += "ORDER BY USED_DAYS DESC";
                    else if(sort.equals("TOTAL_DESC")) sql += "ORDER BY TOTAL_DAYS DESC";
                    else sql += "ORDER BY REMAIN DESC"; // 기본값

                    pstmt = conn.prepareStatement(sql);
                    
                    if(dept != null && !dept.equals("ALL")) {
                        pstmt.setString(1, dept);
                    }

                    rs = pstmt.executeQuery();
                    
                    while(rs.next()) {
                        String name = rs.getString("NAME");
                        String firstChar = name.substring(0, 1);
            %>
                <div class="stat-item">
                    <div class="stat-info">
                        <div class="avatar"><%= firstChar %></div>
                        <div class="text-group">
                            <span class="name"><%= name %></span>
                            <span class="dept"><%= rs.getString("DEPARTMENT") %></span>
                        </div>
                    </div>
                    <div class="stat-numbers">
                        <div class="remain"><%= rs.getDouble("REMAIN") %>일 남음</div>
                        <div class="sub-text">
                            총 <%= rs.getDouble("TOTAL_DAYS") %> / 사용 <%= rs.getDouble("USED_DAYS") %>
                        </div>
                    </div>
                </div>
            <%
                    }
                } catch(Exception e) { e.printStackTrace(); }
                finally {
                    if(rs!=null) rs.close();
                    if(pstmt!=null) pstmt.close();
                    if(conn!=null) conn.close();
                }
            %>
        </div>
    </div>
</body>
</html>