package com.bigcat.dbms.model;

/**
 * rest(ajax)请求返回结果
 */
public class RestResult {
    boolean success;
    String data;
    String message;

    public RestResult(boolean result, String message) {
        this.success = result;
        this.message = message;
    }

    public static RestResult fail(String message) {
        RestResult restResult = new RestResult(false, message);
        return restResult;
    }

    public static RestResult success(String data, String message) {
        RestResult restResult = new RestResult(true, message);
        restResult.setData(data);
        return restResult;
    }

    public boolean isSuccess() {
        return success;
    }

    public void setSuccess(boolean success) {
        this.success = success;
    }

    public String getData() {
        return data;
    }

    public void setData(String data) {
        this.data = data;
    }

    public String getMessage() {
        return message;
    }

    public void setMessage(String message) {
        this.message = message;
    }
}
