<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" %>

<%
    request.setCharacterEncoding("UTF-8");
    
    // 모드 설정 (register: 회원가입, search: 검색, update: 수정)
    String mode = request.getParameter("mode");
    String msg = null;
    String msgType = null;

    // --- DB 연결 준비 ---
    Connection con = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    String dbURL = "jdbc:oracle:thin:@localhost:1521:xe";
    String dbID = "team_project";
    String dbPW = "teamproject";

    // 검색된 정보를 담을 변수들
    boolean isFound = false;
    String s_empId = request.getParameter("searchEmpId");
    String val_loginId = "";
    String val_name = "";
    String val_ssn = "";
    String val_salary = "";
    String val_edu = "";
    String val_dept = "";
    String val_hireDate = ""; // YYYY-MM-DD 형식

    try {
        Class.forName("oracle.jdbc.driver.OracleDriver");
        con = DriverManager.getConnection(dbURL, dbID, dbPW);

        // ---------------------------------------------------------
        // 1. 회원가입 로직 (INSERT)
        // ---------------------------------------------------------
        if ("register".equals(mode)) {
            String regId = request.getParameter("regId");
            String regPwd = request.getParameter("regPwd");

            // ID 중복 체크
            pstmt = con.prepareStatement("SELECT COUNT(*) FROM EMPLOYEE WHERE LOGIN_ID = ?");
            pstmt.setString(1, regId);
            rs = pstmt.executeQuery();
            rs.next();
            int cnt = rs.getInt(1);
            rs.close();
            pstmt.close();

            if (cnt > 0) {
                msg = "이미 사용 중인 ID입니다.";
                msgType = "error";
            } else {
                // 신규 등록
                String sql = "INSERT INTO EMPLOYEE (EMPLOYEE_ID, LOGIN_ID, PASSWORD, NAME, SSN, SALARY, EDUCATION) " +
                             "VALUES (EMP_SEQ.NEXTVAL, ?, ?, '신입직원', '900101-1000000', 30000000, '학사')";
                pstmt = con.prepareStatement(sql);
                pstmt.setString(1, regId);
                pstmt.setString(2, regPwd);
                pstmt.executeUpdate();
                msg = "회원가입이 완료되었습니다!";
                msgType = "success";
            }
        }

        // ---------------------------------------------------------
        // 2. 직원 검색 로직 (SELECT)
        // ---------------------------------------------------------
        if (("search".equals(mode) || "update".equals(mode)) && s_empId != null) {
            String sql = "SELECT LOGIN_ID, NAME, SSN, SALARY, EDUCATION, DEPARTMENT, " +
                         "TO_CHAR(HIRE_DATE, 'YYYY-MM-DD') AS H_DATE " +
                         "FROM EMPLOYEE WHERE EMPLOYEE_ID = ?";
            pstmt = con.prepareStatement(sql);
            pstmt.setString(1, s_empId);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                isFound = true;
                val_loginId = rs.getString("LOGIN_ID");
                val_name = rs.getString("NAME");
                val_ssn = rs.getString("SSN");
                val_salary = rs.getString("SALARY");
                val_edu = rs.getString("EDUCATION");
                val_dept = rs.getString("DEPARTMENT"); // DB값 (ex: MANAGEMENT)
                val_hireDate = rs.getString("H_DATE");
            } else {
                if("search".equals(mode)) {
                    msg = "해당 직원번호(" + s_empId + ")를 찾을 수 없습니다.";
                    msgType = "error";
                }
            }
            rs.close();
            pstmt.close();
        }

        // ---------------------------------------------------------
        // 3. 직원 정보 수정 로직 (UPDATE)
        // ---------------------------------------------------------
        if ("update".equals(mode) && isFound) {
            String u_pwd = request.getParameter("editPwd");
            String u_edu = request.getParameter("editEdu");
            String u_dept = request.getParameter("editDept");
            String u_hire = request.getParameter("editHireDate");

            // 비밀번호가 입력되지 않았으면 업데이트하지 않거나, 기존 로직 유지 (여기서는 빈값 허용시 그대로 업데이트)
            // SQL 작성
            String updateSql = "UPDATE EMPLOYEE SET " +
                               "PASSWORD = ?, " +
                               "EDUCATION = ?, " +
                               "DEPARTMENT = ?, " +
                               "HIRE_DATE = TO_DATE(?, 'YYYY-MM-DD') " +
                               "WHERE EMPLOYEE_ID = ?";
            
            pstmt = con.prepareStatement(updateSql);
            pstmt.setString(1, u_pwd);
            pstmt.setString(2, u_edu);
            
            // 부서: 빈 문자열이면 NULL 처리, 아니면 값 넣기
            if(u_dept == null || u_dept.equals("")) {
                pstmt.setNull(3, java.sql.Types.VARCHAR);
            } else {
                pstmt.setString(3, u_dept);
            }

            // 날짜: 빈 문자열이면 NULL 처리
            if(u_hire == null || u_hire.equals("")) {
                pstmt.setString(4, null); // TO_DATE(NULL) -> NULL
            } else {
                pstmt.setString(4, u_hire);
            }

            pstmt.setString(5, s_empId);
            
            int result = pstmt.executeUpdate();
            if(result > 0) {
                msg = "회원정보가 성공적으로 변경되었습니다.";
                msgType = "success";
                
                // 업데이트 후 변경된 값을 화면에 다시 보여주기 위해 변수 갱신
                val_edu = u_edu;
                val_dept = u_dept;
                val_hireDate = u_hire;
            } else {
                msg = "정보 변경에 실패했습니다.";
                msgType = "error";
            }
        }

    } catch(Exception e) {
        e.printStackTrace();
        msg = "시스템 오류: " + e.getMessage();
        msgType = "error";
    } finally {
        if(rs != null) try { rs.close(); } catch(Exception e) {}
        if(pstmt != null) try { pstmt.close(); } catch(Exception e) {}
        if(con != null) try { con.close(); } catch(Exception e) {}
    }
%>

<html>
<head>
    <title>시스템 관리</title>
    <style>
        /* Toss Style CSS */
        body { 
            margin: 0; padding: 0; background-color: #f2f4f6; 
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif; 
            color: #191f28; 
            display: flex; justify-content: center; align-items: flex-start; /* 위쪽 정렬 */
            min-height: 100vh; padding-top: 40px;
        }
        
        .main-wrapper { width: 100%; max-width: 450px; padding: 0 20px; }
        
        .card { 
            background: white; border-radius: 24px; padding: 30px; 
            box-shadow: 0 2px 10px rgba(0,0,0,0.03); margin-bottom: 20px; 
        }

        h2 { font-size: 22px; font-weight: 700; margin-top: 0; margin-bottom: 20px; text-align: center; }
        h3 { font-size: 18px; font-weight: 600; margin-bottom: 15px; color: #333; border-bottom: 2px solid #f2f4f6; padding-bottom: 10px;}

        /* Form Elements */
        .form-group { margin-bottom: 15px; }
        label { display: block; font-size: 13px; font-weight: 600; color: #8b95a1; margin-bottom: 6px; }
        
        input[type="text"], input[type="password"], input[type="number"], input[type="date"], select {
            width: 100%; padding: 12px; border-radius: 12px; border: 1px solid #d1d6db; 
            font-size: 15px; background-color: white; outline: none; box-sizing: border-box; transition: all 0.2s;
        }
        
        /* 읽기 전용 필드 스타일 */
        input[readonly] { background-color: #f9fafb; color: #8b95a1; cursor: not-allowed; border-color: #f2f4f6; }

        input:focus, select:focus { border-color: #3182f6; box-shadow: 0 0 0 2px rgba(49, 130, 246, 0.1); }

        button.action-btn { 
            background: #3182f6; color: white; border: none; padding: 14px; 
            border-radius: 12px; font-weight: bold; cursor: pointer; width: 100%; 
            font-size: 15px; margin-top: 10px; transition: background 0.2s;
        }
        button.action-btn:hover { background: #1b64da; }
        
        button.secondary-btn {
            background: #e8f3ff; color: #3182f6; margin-top: 0;
        }
        button.secondary-btn:hover { background: #dbeafe; }

        .search-box { display: flex; gap: 10px; }

        /* Alert Messages */
        .alert { padding: 14px; border-radius: 12px; font-size: 14px; margin-bottom: 20px; text-align: center; font-weight: 600; }
        .alert.error { background-color: #fff5f5; color: #e93e3e; }
        .alert.success { background-color: #e6fcf5; color: #0ca678; }

    </style>
</head>
<body>

<div class="main-wrapper">
    
    <% if(msg != null) { %>
        <div class="alert <%= msgType %>">
            <%= msg %>
        </div>
    <% } %>

    <div class="card">
        <h2>직원 정보 수정</h2>
        
        <form method="POST">
            <input type="hidden" name="mode" value="search">
            <div class="form-group">
                <label>직원번호 검색</label>
                <div class="search-box">
                    <input type="number" name="searchEmpId" placeholder="ID 입력 (예: 13001)" value="<%= s_empId != null ? s_empId : "" %>" required>
                    <button type="submit" class="action-btn secondary-btn" style="width: 80px;">검색</button>
                </div>
            </div>
        </form>

        <% if(isFound) { %>
        <hr style="border: 0; border-top: 1px solid #f2f4f6; margin: 20px 0;">
        
        <form method="POST">
            <input type="hidden" name="mode" value="update">
            <input type="hidden" name="searchEmpId" value="<%= s_empId %>">

            <div class="form-group">
                <label>이름 / 로그인ID</label>
                <div style="display:flex; gap:10px;">
                    <input type="text" value="<%= val_name %>" readonly>
                    <input type="text" value="<%= val_loginId %>" readonly>
                </div>
            </div>
            
            <div class="form-group">
                <label>비밀번호 변경</label>
                <input type="password" name="editPwd" placeholder="새 비밀번호 입력">
            </div>

            <div class="form-group">
                <label>최종 학력</label>
                <select name="editEdu">
                    <option value="고졸" <%= "고졸".equals(val_edu) ? "selected" : "" %>>고졸</option>
                    <option value="전문학사" <%= "전문학사".equals(val_edu) ? "selected" : "" %>>전문학사</option>
                    <option value="학사" <%= "학사".equals(val_edu) ? "selected" : "" %>>학사</option>
                    <option value="석사" <%= "석사".equals(val_edu) ? "selected" : "" %>>석사</option>
                    <option value="박사" <%= "박사".equals(val_edu) ? "selected" : "" %>>박사</option>
                </select>
            </div>

            <div class="form-group">
                <label>부서 배정</label>
                <select name="editDept">
                    <option value="" <%= (val_dept == null) ? "selected" : "" %>>미정 (Null)</option>
                    <option value="MANAGEMENT" <%= "MANAGEMENT".equals(val_dept) ? "selected" : "" %>>경영관리 (MANAGEMENT)</option>
                    <option value="MARKETING" <%= "MARKETING".equals(val_dept) ? "selected" : "" %>>마케팅 (MARKETING)</option>
                    <option value="RESEARCH" <%= "RESEARCH".equals(val_dept) ? "selected" : "" %>>연구소 (RESEARCH)</option>
                    <option value="DEVELOPMENT" <%= "DEVELOPMENT".equals(val_dept) ? "selected" : "" %>>개발자 (DEVELOPMENT)</option>
                </select>
            </div>

            <div class="form-group">
                <label>입사 일자</label>
                <input type="date" name="editHireDate" value="<%= val_hireDate != null ? val_hireDate : "" %>">
            </div>

            <button type="submit" class="action-btn">변경 내용 저장</button>
        </form>
        <% } %>
    </div>

    <div class="card">
        <h2>신규 회원가입</h2>
        <form method="POST">
            <input type="hidden" name="mode" value="register">
            <div class="form-group">
                <label for="regId">아이디</label>
                <input type="text" id="regId" name="regId" placeholder="사용할 아이디" required>
            </div>
            
            <div class="form-group">
                <label for="regPwd">비밀번호</label>
                <input type="password" id="regPwd" name="regPwd" placeholder="비밀번호" required>
            </div>

            <button type="submit" class="action-btn">가입하기</button>
        </form>
    </div>

</div>

</body>
</html>