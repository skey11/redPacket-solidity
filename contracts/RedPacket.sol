// SPDX-License-Identifier: GPL-3.0
pragma solidity >= 0.7.0 < 0.9.0;

contract RedPacket {
    //定一个红包主题
    address payable public wy;
    //定义一个红包金额
    uint256 public totalAmount;
    //是否等额
    bool public isEqual;
    //红包数量
    uint256 public count;
    //红包轮次，init 时自增，用于区分不同批次的红包
    uint256 public round;
    //记录每个地址上次领取的轮次，避免不同轮次相互影响
    mapping(address => uint256) private grabbedRound;

    enum GrabStatus {
        Success,
        AlreadyGrabbed,
        Empty,
        AmountExhausted
    }

    event RedPacketInitialized(
        address indexed creator,
        uint256 totalAmount,
        uint256 count,
        bool isEqual
    );

    event GrabResult(
        address indexed grabber,
        uint256 amount,
        uint256 remainingCount,
        uint256 remainingAmount,
        GrabStatus status
    );

    event RedPacketFinished(uint256 remainingCount, uint256 remainingAmount);

    function init(uint256 c, bool _isEqual) payable public {
        require(msg.value > 0, "amount must > 0");
        wy = payable(msg.sender);
        count = c;
        isEqual = _isEqual;
        totalAmount = msg.value;
        round += 1;

        emit RedPacketInitialized(msg.sender, msg.value, c, _isEqual);
    }
    // 合约本身就具有一个余额
    function getBalance() public view returns (uint256) {
        return address(this).balance;
    }

    // 查询当前轮次是否领过
    function isGrabbed(address user) public view returns (bool) {
        return grabbedRound[user] == round;
    }
    //领取红包
    function grabRedPacket() public {
        if (count == 0) {
            emit GrabResult(msg.sender, 0, 0, totalAmount, GrabStatus.Empty);
            return;
        }
        //你是不是领过红包
        if (isGrabbed(msg.sender)) {
            emit GrabResult(
                msg.sender,
                0,
                count,
                totalAmount,
                GrabStatus.AlreadyGrabbed
            );
            return;
        }
        //红包金额还够不够
        if (totalAmount == 0) {
            emit GrabResult(
                msg.sender,
                0,
                count,
                0,
                GrabStatus.AmountExhausted
            );
            return;
        }
        grabbedRound[msg.sender] = round;

        uint256 amount;
        if (count == 1) {
            //发红包的人也能领
            amount = totalAmount;
        } else if (isEqual) {
            amount = totalAmount / count;
        } else {
            //如果不是等额红包，计算一个10以内的随机数
            uint256 random = (uint256(
                keccak256(
                    abi.encodePacked(
                        msg.sender,
                        wy,
                        count,
                        totalAmount,
                        block.timestamp
                    )
                )
            ) % 8) + 1;
             //准备发红包的金额
            amount = (totalAmount * random) / 10;
        }

        //避免极端情况下金额为0
        if (amount == 0) {
            amount = 1;
        }
        if (amount > totalAmount) {
            amount = totalAmount;
        }

        payable(msg.sender).transfer(amount);
        totalAmount -= amount;
        count --;

        emit GrabResult(
            msg.sender,
            amount,
            count,
            totalAmount,
            GrabStatus.Success
        );

        if (count == 0 || totalAmount == 0) {
            emit RedPacketFinished(count, totalAmount);
        }
    }

}
