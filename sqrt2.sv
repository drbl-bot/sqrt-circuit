module sqrt2(
    inout   wire[15:0] IO_DATA,
    output  wire IS_NAN,
    output  wire IS_PINF,
    output  wire IS_NINF,
    output  wire RESULT,
    input   wire CLK,
    input   wire ENABLE
    ); 
    
    reg[15:0] data = 16'hzzzz;
    reg[15:0] result = 16'hzzzz;
    reg bool_res = 0;
    reg[15:0] iter_counter = 0;

    reg denorm = 0;
    reg[4:0] diff = 0;

    reg[11:0] mant_data = 0;
    reg[10:0] mant_res = 0;
    reg[31:0] mant_rem = 0;
    reg mant_on_flag = 0;
    reg mant_off_flag = 0;

    reg exp_even = 0;
    reg[15:0] exp_data = 0;

    reg input_flag = 0;
    reg output_flag = 0;

    reg nan = 0;
    reg pinf = 0;
    reg ninf = 0;
    reg zer = 0;
    reg neg = 0;
    reg edge_case = 0;

    reg[15:0] ans = 0;

    

    always @(posedge CLK) begin        
        input_flag = 1;
        iter_counter = iter_counter + 1;

        if ((data !== 16'bz) && (data !== 16'bX) && (mant_on_flag != 1)) begin
            mant_on_flag = 1;
            // $display("WWWW");
            if ((data[14:10] == 5'b11111) && (data[9:0] > 0)) begin 
                // $display("nan");
                edge_case = 1;
                nan = 1;
            end else if (data[15] == 1) begin 
                // $display("neg");
                edge_case = 1;
                neg = 1;
            end else if (data == 0) begin 
                // $display("zer");
                edge_case = 1;
                zer = 1;
            end else if (data == 16'h7c00) begin 
                // $display("pinf");
                edge_case = 1;
                pinf = 1;
            end else if (data[14:10] == 0) begin
                // $display("denorm");
                denorm = 1;
            end


            case(1)
            data[9]: begin diff = 0; mant_data[9:0] = data[9:0]; end
            data[8]: begin diff = 1; mant_data[9:1] = data[8:0]; end
            data[7]: begin diff = 2; mant_data[9:2] = data[7:0]; end
            data[6]: begin diff = 3; mant_data[9:3] = data[6:0]; end
            data[5]: begin diff = 4; mant_data[9:4] = data[5:0]; end
            data[4]: begin diff = 5; mant_data[9:5] = data[4:0]; end
            data[3]: begin diff = 6; mant_data[9:6] = data[3:0]; end
            data[2]: begin diff = 7; mant_data[9:7] = data[2:0]; end
            data[1]: begin diff = 8; mant_data[9:8] = data[1:0]; end
            data[0]: begin diff = 9; mant_data[9:9] = data[0:0]; end
            endcase

            if (denorm == 0) begin
                mant_data = data[9:0] | (1 << 10);
            end else begin
                mant_data = mant_data << 1;
            end

            if (denorm == 1) begin
                exp_data = (14 + diff);
                exp_even = exp_data[0];
                exp_data = 14 - (exp_data >> 1);
            end else begin
                if (data[14:10] >= 15) begin
                    exp_data = 15 - data[14:10];
                    exp_even = exp_data[0];
                    exp_data = 15 - ((exp_data >> 1) + exp_data[0]);
                end else begin  
                    exp_data = (data[14:10] - 15);
                    exp_even = exp_data[0];
                    exp_data = 15 + (exp_data >> 1);
                end
            end
            // // $display(exp_data[4:0]);

            if ((denorm == 1) && (exp_even == 0)) begin
                // $display("PPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPP");
                mant_data = mant_data << 1;
            end else if ((denorm == 0) && (exp_even == 1)) begin
                // $display("PPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPP");
                mant_data = mant_data << 1;
            end

            ans[14:10] = exp_data[4:0];
        end
        
        if (mant_off_flag == 1) begin
            ans[9:0] = mant_res[9:0];
        end        

        if ((iter_counter > 1) && (edge_case == 1)) begin 
            bool_res = 1;
            if (neg) begin
                result = 16'hfe00;
                nan = 1;
            end else if (nan == 1) begin
                result = data | 16'h0200;
            end else if (pinf == 1) begin
                result = 16'h7c00;
            end else if (zer == 1) begin
                result = 0;
            end
        end else if (((iter_counter > 1) && (iter_counter < 13)) && (edge_case == 0)) begin
            result = ans;
        end 

        if (output_flag == 1) begin
            bool_res = 1;
        end  
    end
    

    always @(ENABLE == 1 && input_flag != 1) begin
        if ((IO_DATA !== 16'bz) && (IO_DATA !== 16'bX)) begin
            data = IO_DATA;
            input_flag = 1;
        end
    end

    always @(negedge CLK) begin
        if (iter_counter == 11) begin
            // // $display("OUTPUT");
            output_flag = 1;
        end

        if (mant_on_flag == 1) begin
            mant_off_flag = 1;
        end

        if ((mant_off_flag == 1) && (input_flag == 1)) begin
            // $display("mant+ %d %b %d %d %d", mant_data, mant_res, mant_rem, mant_data[11:10], iter_counter);
            if (((mant_res << 2) + 1) <= ((mant_rem << 2) + mant_data[11:10])) begin
                mant_rem = ((mant_rem << 2) + mant_data[11:10]) - ((mant_res << 2) + 1);
                mant_res = (mant_res << 1) + 1;
            end else begin
                mant_res = mant_res << 1;
                mant_rem = ((mant_rem << 2) + mant_data[11:10]);
            end
            mant_data = mant_data << 2;
        end



    end

    always @(edge ENABLE) begin
    data = 16'hzzzz;
    result = 16'hzzzz;
    bool_res = 0;
    iter_counter = 0;

    denorm = 0;
    diff = 0;

    mant_data = 0;
    mant_res = 0;
    mant_rem = 0;
    mant_on_flag = 0;
    mant_off_flag = 0;

    exp_even = 0;
    exp_data = 0;

    input_flag = 0;
    output_flag = 0;

    nan = 0;
    pinf = 0;
    ninf = 0;
    zer = 0;
    neg = 0;
    edge_case = 0;

    ans = 0;
    end

    assign IO_DATA = result;
    assign RESULT = bool_res;
    assign IS_NINF = 0;
    assign IS_PINF = pinf;
    assign IS_NAN = nan;

endmodule
